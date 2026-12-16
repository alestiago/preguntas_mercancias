import 'dart:async';

import '../client/store_client.dart';
import '../client/store_client_exception.dart';
import '../client/store_failure.dart';
import '../client/store_transaction.dart';
import '../models/purchase.dart';
import '../models/purchase_outcome.dart';
import '../storage/entitlement_storage.dart';
import '../storage/local_value.dart';
import 'delivery_ledger.dart';
import 'purchase_reconciler.dart';

/// Everything that talks to the store for one app: it listens to its
/// transactions, opens one payment sheet at a time, and syncs.
///
/// It is the only writer of the purchases. Changes go one at a time: each is
/// shown to watchers, saved, and only then finished with the store, so a
/// paid purchase is never lost if the app dies. Asking the store stays
/// outside that queue, so a slow restore never blocks a new payment.
final class PurchaseCoordinator {
  PurchaseCoordinator({
    required this._client,
    required this._reconciler,
    required this._purchases,
    required this._storage,
    required this._now,
    required this._log,
  }) {
    _subscription = _client.transactions
        .asyncMap(_handleTransaction)
        .listen(
          null,
          onError: (Object error, StackTrace stackTrace) {
            _log(error, stackTrace);
            _lostConnection();
          },
          onDone: () {
            _streamEnded = true;
            _lostConnection();
          },
        );
    unawaited(_syncInBackground());
  }

  final StoreClient _client;
  final PurchaseReconciler _reconciler;
  final LocalValue<List<Purchase>> _purchases;
  final EntitlementStorage _storage;
  final DateTime Function() _now;
  final void Function(Object error, [StackTrace? stackTrace]) _log;

  final _ledger = DeliveryLedger();
  late final StreamSubscription<void> _subscription;
  _PurchaseInProgress? _inProgress;
  bool _streamEnded = false;
  bool _closed = false;

  /// The last change of the purchases, so the next one waits for it.
  Future<void> _writes = Future.value();

  /// Opens the store's payment sheet for [productId], and ends with how it
  /// went. While one is open, a second call gets the first one's outcome.
  Future<PurchaseOutcome> buy(String productId) {
    if (_streamEnded || _closed) {
      return Future.value(
        const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
      );
    }
    if (_inProgress case final inProgress?) return inProgress.outcome.future;
    final request = _PurchaseInProgress(productId);
    _inProgress = request;
    unawaited(_start(request));
    return request.outcome.future;
  }

  /// Replaces this store's purchases with what it says the account owns, and
  /// returns the purchases afterwards.
  ///
  /// Throws a [StoreClientException] when the store can't be reached.
  Future<List<Purchase>> sync() async {
    final ticket = _ledger.startSync();
    final owned = await _client.fetchOwnedPurchases();
    return _inTurn(() async {
      final current = await _purchases.read();
      if (_closed) return current;
      final delivered = _ledger.acceptSync(ticket);
      // A sync that started later was applied already.
      if (delivered == null) return current;
      final next = _reconciler.applySync(
        current,
        owned,
        now: _now(),
        delivered: delivered,
      );
      await _saveThenFinish(next, [
        for (final transaction in owned)
          if (!delivered.contains(transaction.productId)) transaction,
      ]);
      return next;
    });
  }

  Future<void> close() async {
    _closed = true;
    _completeAny(const FailedPurchaseOutcome(PurchaseFailureReason.unknown));
    await _subscription.cancel();
    await _writes;
  }

  Future<void> _start(_PurchaseInProgress request) async {
    try {
      await _client.startPurchase(request.productId);
    } on StoreClientException catch (error) {
      _log(error);
      if (_inProgress != request) return;
      final outcome = await _outcomeOfFailure(error.failure, request.productId);
      // A transaction may have ended it meanwhile, and another may be open.
      if (_inProgress == request) _complete(request.productId, outcome);
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      if (_inProgress == request) {
        _complete(
          request.productId,
          const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
        );
      }
    }
  }

  Future<void> _handleTransaction(StoreTransaction transaction) async {
    try {
      switch (transaction) {
        case PurchasedStoreTransaction():
          await _handlePurchased(transaction);
        case PendingStoreTransaction(:final productId):
          _complete(productId, const PendingPurchaseOutcome());
        case CancelledStoreTransaction(:final productId):
          await _finishTransaction(transaction);
          _complete(productId, const CancelledPurchaseOutcome());
        case FailedStoreTransaction(:final productId, :final failure):
          // An unverified purchase is never finished: the Play Store refunds
          // it, and the App Store keeps it out of what the account owns.
          if (failure != StoreFailure.unverified) {
            await _finishTransaction(transaction);
          }
          _complete(productId, await _outcomeOfFailure(failure, productId));
      }
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      _complete(
        transaction.productId,
        const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
      );
    }
  }

  Future<void> _handlePurchased(PurchasedStoreTransaction transaction) async {
    final productId = transaction.productId;
    if (!_reconciler.recognizes(productId)) {
      await _finishTransaction(transaction);
      return;
    }
    final purchases = await _commitDelivery(transaction);
    final purchase = purchases
        .where(
          (purchase) =>
              purchase.store == _client.store &&
              purchase.entitlement.id == productId,
        )
        .firstOrNull;
    if (purchase != null) {
      _complete(productId, CompletedPurchaseOutcome(purchase));
    }
  }

  /// Adds the purchase [transaction] delivers, and returns the purchases
  /// afterwards.
  Future<List<Purchase>> _commitDelivery(
    PurchasedStoreTransaction transaction,
  ) => _inTurn(() async {
    final current = await _purchases.read();
    if (_closed) return current;
    _ledger.recordDelivery(transaction.productId);
    final next = _reconciler.applyDelivery(current, transaction, now: _now());
    await _saveThenFinish(next, [transaction]);
    return next;
  });

  /// Runs [change] once every earlier change of the purchases is done, so
  /// each reads what the one before left.
  Future<T> _inTurn<T>(Future<T> Function() change) {
    final result = _writes.then((_) => change());
    _writes = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Shows [next] to watchers and saves it, then tells the store that
  /// [delivered] were delivered. If saving fails they aren't finished: the
  /// purchases still count until the app closes, and the store delivers
  /// them again.
  Future<void> _saveThenFinish(
    List<Purchase> next,
    List<StoreTransaction> delivered,
  ) async {
    await _purchases.write(next);
    try {
      await _storage.savePurchases(next);
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return;
    }
    for (final transaction in delivered) {
      await _finishTransaction(transaction);
    }
  }

  void _lostConnection() {
    if (_closed) return;
    _completeAny(
      const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
    );
    // The store may have charged the user before the connection was lost.
    unawaited(_syncInBackground());
  }

  Future<void> _syncInBackground() async {
    try {
      await sync();
    } on Object catch (error, stackTrace) {
      // Offline, say: the local copy stands until the next sync.
      _log(error, stackTrace);
    }
  }

  /// What a failed purchase of [productId] means for the user. The account
  /// may already own the product (bought on another device, or left
  /// unfinished): a sync then finds it, and the purchase is complete.
  Future<PurchaseOutcome> _outcomeOfFailure(
    StoreFailure failure,
    String? productId,
  ) async {
    if (failure == StoreFailure.alreadyOwned && productId != null) {
      try {
        final purchases = await sync();
        final now = _now();
        final owned = purchases
            .where(
              (purchase) =>
                  purchase.entitlement.id == productId &&
                  purchase.isActiveAt(now),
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
  /// [productId]. A null [productId], when the store doesn't say which
  /// product, ends whichever is waiting.
  void _complete(String? productId, PurchaseOutcome outcome) {
    final inProgress = _inProgress;
    if (inProgress == null ||
        (productId != null && productId != inProgress.productId)) {
      return;
    }
    _inProgress = null;
    inProgress.outcome.complete(outcome);
  }

  /// Ends whichever purchase [buy] waits for with [outcome].
  void _completeAny(PurchaseOutcome outcome) => _complete(null, outcome);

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
}

final class _PurchaseInProgress {
  _PurchaseInProgress(this.productId);

  final String productId;
  final Completer<PurchaseOutcome> outcome = Completer();
}
