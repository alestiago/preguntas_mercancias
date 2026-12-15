import 'dart:async';

import 'package:dart_kit/dart_kit.dart';

import '../client/purchase_client.dart';
import '../client/purchase_client_exception.dart';
import '../client/store_failure.dart';
import '../client/store_transaction.dart';
import '../models/purchase.dart';
import '../models/purchase_outcome.dart';
import '../storage/entitlement_storage.dart';
import 'purchase_reconciler.dart';

/// Owns the store subscription and the single payment sheet for one app.
final class PurchaseCoordinator {
  PurchaseCoordinator({
    required this._client,
    required this._reconciler,
    required this._storage,
    required this._purchases,
    required this._now,
    required this._log,
  }) {
    _subscription = _client.transactions
        .asyncMap(_handleTransaction)
        .listen(
          null,
          onError: (Object error, StackTrace stack) {
            _log(error, stack);
            _lostConnection();
          },
          onDone: () {
            _streamEnded = true;
            _lostConnection();
          },
        );
    unawaited(_syncInBackground());
  }

  final PurchaseClient _client;
  final PurchaseReconciler _reconciler;
  final EntitlementStorage _storage;
  final Future<WatchedValue<List<Purchase>>> _purchases;
  final DateTime Function() _now;
  final void Function(Object, [StackTrace?]) _log;
  late final StreamSubscription<void> _subscription;
  _PurchaseInProgress? _inProgress;
  bool _streamEnded = false;
  bool _closed = false;
  Future<void> _writes = Future.value();
  int _requestedSync = 0;
  int _appliedSync = 0;
  int _deliveries = 0;
  final Map<String, int> _lastDelivery = {};

  Future<PurchaseOutcome> buy(String productId) {
    if (_streamEnded || _closed) {
      return Future.value(
        const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
      );
    }
    final active = _inProgress;
    if (active != null) return active.outcome.future;
    final request = _PurchaseInProgress(productId);
    _inProgress = request;
    unawaited(_start(request));
    return request.outcome.future;
  }

  Future<void> _start(_PurchaseInProgress request) async {
    try {
      await _client.startPurchase(request.productId);
    } on PurchaseClientException catch (error) {
      _log(error);
      if (_inProgress != request) return;
      final outcome = await _outcomeOfFailure(error.failure, request.productId);
      if (_inProgress == request) {
        _completePendingRequest(request.productId, outcome);
      }
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      if (_inProgress == request) {
        _completePendingRequest(
          request.productId,
          const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
        );
      }
    }
  }

  void _lostConnection() {
    if (_closed) return;
    _completePendingRequest(
      '',
      const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
    );
    // The store may have charged the user before the connection was lost.
    unawaited(_syncInBackground());
  }

  Future<void> close() async {
    _closed = true;
    _completePendingRequest(
      '',
      const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
    );
    await _subscription.cancel();
    await _writes;
  }

  Future<void> _handleTransaction(StoreTransaction transaction) async {
    try {
      switch (transaction) {
        case PurchasedStoreTransaction():
          await _handlePurchased(transaction);
        case PendingStoreTransaction():
          _completePendingRequest(
            transaction.productId,
            const PendingPurchaseOutcome(),
          );
        case CancelledStoreTransaction():
          await _finishTransaction(transaction);
          _completePendingRequest(
            transaction.productId,
            const CancelledPurchaseOutcome(),
          );
        case FailedStoreTransaction(:final failure):
          // An unverified purchase is never finished: the Play Store refunds
          // it, and the App Store keeps it out of what the account owns.
          if (failure != StoreFailure.unverified) {
            await _finishTransaction(transaction);
          }
          _completePendingRequest(
            transaction.productId,
            await _outcomeOfFailure(failure, transaction.productId),
          );
      }
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      _completePendingRequest(
        transaction.productId,
        const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
      );
    }
  }

  Future<void> _handlePurchased(PurchasedStoreTransaction transaction) async {
    if (!_reconciler.recognizes(transaction.productId)) {
      await _finishTransaction(transaction);
      return;
    }
    final updated = await _commit([transaction]);
    final purchase = updated
        .where(
          (p) =>
              p.store == _client.store &&
              p.entitlement.id == transaction.productId,
        )
        .firstOrNull;
    if (purchase != null) {
      _completePendingRequest(
        transaction.productId,
        CompletedPurchaseOutcome(purchase),
      );
    }
  }

  /// Fetch outside the write queue so a slow restore cannot block a payment.
  Future<List<Purchase>> sync() async {
    final sequence = ++_requestedSync;
    final before = _deliveries;
    final owned = await _client.fetchOwnedPurchases();
    if (_closed) return (await _purchases).value;
    return _commit(owned, syncSequence: sequence, deliveredBefore: before);
  }

  /// Serialize the read, merge, publish, persist and acknowledge steps.
  /// Every operation reads the last committed state when its turn starts.
  Future<List<Purchase>> _commit(
    List<PurchasedStoreTransaction> transactions, {
    int? syncSequence,
    int deliveredBefore = 0,
  }) {
    final result = _writes.then((_) async {
      final purchases = await _purchases;
      if (_closed) return purchases.value;
      final protected = <String>{};
      if (syncSequence != null) {
        if (syncSequence <= _appliedSync) return purchases.value;
        _appliedSync = syncSequence;
        for (final entry in _lastDelivery.entries) {
          if (entry.value > deliveredBefore) protected.add(entry.key);
        }
      } else {
        _lastDelivery[transactions.single.productId] = ++_deliveries;
      }
      final next = _reconciler.reconcile(
        purchases.value,
        transactions,
        now: _now(),
        snapshot: syncSequence != null,
        protectedProducts: protected,
      );
      final saved = await _save(purchases, next);
      if (saved) {
        for (final transaction in transactions) {
          if (!protected.contains(transaction.productId)) {
            await _finishTransaction(transaction);
          }
        }
      }
      return purchases.value;
    });
    _writes = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _syncInBackground() async {
    try {
      await sync();
    } on Object catch (error, stackTrace) {
      // Offline, say: the local copy stands until the next sync.
      _log(error, stackTrace);
    }
  }

  /// What a failed purchase means for the user. The account may already own
  /// the product (bought on another device, or left unfinished): a sync then
  /// finds it, and the purchase is complete.
  Future<PurchaseOutcome> _outcomeOfFailure(
    StoreFailure failure,
    String productId,
  ) async {
    if (failure == StoreFailure.alreadyOwned) {
      try {
        final purchases = await sync();
        final owned = purchases
            .where(
              (purchase) =>
                  purchase.entitlement.id == productId &&
                  purchase.isActiveAt(_now()),
            )
            .firstOrNull;
        if (owned != null) {
          return CompletedPurchaseOutcome(owned);
        }
      } on Object catch (error, stackTrace) {
        _log(error, stackTrace);
      }
    }
    return FailedPurchaseOutcome(switch (failure) {
      StoreFailure.storeUnavailable => PurchaseFailureReason.storeUnavailable,
      StoreFailure.paymentNotAllowed => PurchaseFailureReason.paymentNotAllowed,
      StoreFailure.productUnavailable => PurchaseFailureReason.offerUnavailable,
      StoreFailure.alreadyOwned ||
      StoreFailure.unverified ||
      StoreFailure.unknown => PurchaseFailureReason.unknown,
    });
  }

  /// Ends the purchase [buy] waits for with [outcome], when it is for
  /// [productId]. An empty [productId] (a store that doesn't say) ends any.
  void _completePendingRequest(String productId, PurchaseOutcome outcome) {
    final inProgress = _inProgress;
    if (inProgress == null ||
        (productId.isNotEmpty && productId != inProgress.productId)) {
      return;
    }
    _inProgress = null;
    inProgress.outcome.complete(outcome);
  }

  Future<void> _finishTransaction(StoreTransaction transaction) async {
    if (!transaction.needsFinishing) {
      return;
    }
    try {
      await _client.finishTransaction(transaction);
    } on Object catch (error, stackTrace) {
      // The store delivers it again; the next sync finishes it.
      _log(error, stackTrace);
    }
  }

  /// Shows [next] to watchers, then saves it. Returns whether it was saved;
  /// if not, it is still owned until the app closes.
  Future<bool> _save(
    WatchedValue<List<Purchase>> purchases,
    List<Purchase> next,
  ) async {
    purchases.value = next;
    try {
      await _storage.savePurchases(next);
      return true;
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return false;
    }
  }
}

final class _PurchaseInProgress {
  _PurchaseInProgress(this.productId);

  final String productId;
  final Completer<PurchaseOutcome> outcome = Completer();
}
