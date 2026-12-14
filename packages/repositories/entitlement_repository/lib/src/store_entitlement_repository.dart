import 'dart:async';
import 'dart:developer' as developer;

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'affiliate.dart';
import 'purchase.dart';
import 'purchase_client.dart';
import 'purchase_offer.dart';
import 'purchase_outcome.dart';
import 'entitlement_repository.dart';
import 'entitlement_storage.dart';

/// Loads the affiliates whose codes are valid, such as a list in the app or
/// remote configuration. Throws when they can't be loaded.
typedef LoadAffiliates = Future<List<Affiliate>> Function();

/// [EntitlementRepository] over the device's store ([PurchaseClient]) and a local
/// copy ([EntitlementStorage]), under one app's [policy].
///
/// The access counts the purchases that haven't ended, or in a debug build
/// ([allowsOverride]) the developer override when one is set, and the uses
/// saved in the local copy. A purchase ends after the time [policy] gives its
/// entitlement (`FeaturePolicy.durations`), counted from the day it was paid:
/// the stores don't say, as nothing here asks a server.
///
/// An entitlement's store product has the entitlement's id as its product ID:
/// [Entitlement.premium] is the product "premium" on every store.
///
/// On creation it reads the local copy, listens to the store's transactions,
/// and syncs with the store: the store's answer replaces the purchases of
/// that store in the local copy, so a refunded purchase goes away. Purchases
/// from other stores (the web, later) stay. A failed sync changes nothing.
///
/// Without a client (a platform with no store, such as the web) nothing is
/// for sale: [offerFor] returns null, and [restore] returns what the local
/// copy has.
final class StoreEntitlementRepository implements EntitlementRepository {
  StoreEntitlementRepository({
    required this._storage,
    required this._loadAffiliates,
    PurchaseClient? client,
    this.policy = FeaturePolicy.unrestricted,
    this.allowsOverride = false,
    DateTime Function()? now,
  }) : _client = client,
       _now = now ?? DateTime.now {
    _purchases = _loadPurchases();
    _affiliate = _loadAffiliate();
    _uses = _loadUses();
    _override = _loadOverride();
    if (client != null) {
      // One at a time, in order: a purchase is saved before the next one is
      // handled.
      _transactionSubscription = client.transactions
          .asyncMap(_handleTransaction)
          .listen(null, onError: _log);
      unawaited(_syncOnStart());
    }
  }

  final EntitlementStorage _storage;
  final LoadAffiliates _loadAffiliates;
  final PurchaseClient? _client;
  final DateTime Function() _now;

  /// The app's rules: what is free, what each entitlement gives, and for how
  /// long.
  final FeaturePolicy policy;

  /// Whether the developer override counts. Only in debug builds, so a
  /// release build never unlocks what wasn't bought, even with the override
  /// saved.
  final bool allowsOverride;

  late final Future<WatchedValue<List<Purchase>>> _purchases;
  late final Future<WatchedValue<Affiliate?>> _affiliate;
  late final Future<WatchedValue<Map<Feature, List<DateTime>>>> _uses;
  late final Future<WatchedValue<Set<Entitlement>?>> _override;

  /// The last [use] call, so the next one waits for it.
  Future<void> _lastUse = Future.value();
  StreamSubscription<void>? _transactionSubscription;

  /// The purchase [buy] waits for, if any.
  _PurchaseInProgress? _inProgress;

  /// How many purchases the store has delivered. A sync whose answer may
  /// predate one of them adds what it found instead of replacing.
  int _deliveredPurchaseCount = 0;

  @override
  Stream<FeatureAccess> watchAccess() async* {
    final purchases = await _purchases;
    final uses = await _uses;
    final override = await _override;
    yield* Rx.combineLatest3(
      purchases.watch(),
      uses.watch(),
      override.watch(),
      (purchases, uses, override) =>
          _access(purchases: purchases, uses: uses, override: override),
    );
  }

  @override
  Future<FeatureDecision> use(Feature feature) {
    final result = _lastUse.then((_) => _use(feature));
    _lastUse = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Stream<Set<Entitlement>?> watchOverride() {
    return Stream.fromFuture(_override)
        .asyncExpand((override) => override.watch());
  }

  @override
  Future<void> setOverride(Set<Entitlement>? entitlements) async {
    final override = await _override;
    await _storage.saveOverride(entitlements);
    override.value = entitlements == null
        ? null
        : Set.unmodifiable(entitlements);
  }

  @override
  Stream<List<Purchase>> watchPurchases() {
    return Stream.fromFuture(_purchases)
        .asyncExpand((purchases) => purchases.watch());
  }

  @override
  Future<PurchaseOffer?> offerFor(Entitlement entitlement) async {
    final client = _client;
    if (client == null) {
      return null;
    }
    final products = await client.products({entitlement.id});
    final product = products
        .where((product) => product.id == entitlement.id)
        .firstOrNull;
    if (product == null) {
      return null;
    }
    // The stores' discounts for one-time products aren't reachable through
    // the client yet (plan §5 and Appendix A): the price is the regular one,
    // and the applied code only attributes.
    return PurchaseOffer(
      id: product.id,
      entitlement: entitlement,
      price: product.price,
      affiliate: (await _affiliate).value,
    );
  }

  @override
  Future<PurchaseOutcome> buy(PurchaseOffer offer) async {
    final client = _client;
    if (client == null) {
      return const FailedPurchaseOutcome(
        PurchaseFailureReason.storeUnavailable,
      );
    }
    final inProgress = _inProgress;
    if (inProgress != null) {
      // The store's sheet is already open: its outcome answers both.
      return inProgress.outcome.future;
    }
    final purchase = _PurchaseInProgress(offer.id);
    _inProgress = purchase;
    try {
      await client.buy(offer.id);
    } on PurchaseClientException catch (error) {
      _log(error);
      _finishInProgress(
        offer.id,
        await _outcomeOfFailure(error.failure, offer.id),
      );
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      _finishInProgress(
        offer.id,
        const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
      );
    }
    return purchase.outcome.future;
  }

  @override
  Future<Set<Entitlement>> restore() async {
    if (_client == null) {
      return _entitlementsOf((await _purchases).value, _now());
    }
    return _entitlementsOf(await _sync(), _now());
  }

  @override
  Future<AffiliateCodeCheck> applyAffiliateCode(String code) async {
    final canonical = code.trim().toUpperCase();
    if (canonical.isEmpty) {
      return const UnknownAffiliateCodeCheck();
    }
    final List<Affiliate> affiliates;
    try {
      affiliates = await _loadAffiliates();
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return const UnavailableAffiliateCodeCheck();
    }
    final affiliate = affiliates
        .where((affiliate) => affiliate.code == canonical)
        .firstOrNull;
    if (affiliate == null) {
      return const UnknownAffiliateCodeCheck();
    }
    try {
      final applied = await _affiliate;
      await _storage.saveAffiliate(affiliate);
      applied.value = affiliate;
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return const UnavailableAffiliateCodeCheck();
    }
    return ValidAffiliateCodeCheck(affiliate);
  }

  @override
  Stream<Affiliate?> watchAffiliate() {
    return Stream.fromFuture(_affiliate)
        .asyncExpand((affiliate) => affiliate.watch());
  }

  @override
  Future<void> removeAffiliateCode() async {
    final applied = await _affiliate;
    await _storage.saveAffiliate(null);
    applied.value = null;
  }

  @override
  Future<void> close() async {
    await _transactionSubscription?.cancel();
    _finishInProgress(
      '',
      const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
    );
    await _lastUse;
    await Future.wait([
      _closeWatched(_purchases),
      _closeWatched(_affiliate),
      _closeWatched(_uses),
      _closeWatched(_override),
    ]);
  }

  Future<FeatureDecision> _use(Feature feature) async {
    final uses = await _uses;
    final access = _access(
      purchases: (await _purchases).value,
      uses: uses.value,
      override: (await _override).value,
    );
    final (:decision, :after) = access.use(feature);
    if (after != null) {
      // Counted at once, saved after: a use that can't be saved still counts
      // until the app closes.
      uses.value = after.uses;
      try {
        await _storage.recordFeatureUse(feature, access.at);
      } on Object catch (error, stackTrace) {
        _log(error, stackTrace);
      }
    }
    return decision;
  }

  FeatureAccess _access({
    required List<Purchase> purchases,
    required Map<Feature, List<DateTime>> uses,
    required Set<Entitlement>? override,
  }) {
    // A purchase that ends while this value is watched counts until the next
    // one; deciding a use reads the time again.
    final at = _now();
    return FeatureAccess(
      policy: policy,
      owned:
          (allowsOverride ? override : null) ?? _entitlementsOf(purchases, at),
      uses: uses,
      at: at,
    );
  }

  Future<WatchedValue<Map<Feature, List<DateTime>>>> _loadUses() async {
    try {
      return WatchedValue(await _storage.loadFeatureUses());
    } on Object catch (error, stackTrace) {
      // Counted from nothing: a broken copy never locks a feature.
      _log(error, stackTrace);
      return WatchedValue(const {});
    }
  }

  Future<WatchedValue<Set<Entitlement>?>> _loadOverride() async {
    try {
      return WatchedValue(await _storage.loadOverride());
    } on Object catch (error, stackTrace) {
      // The purchases count.
      _log(error, stackTrace);
      return WatchedValue(null);
    }
  }

  Future<WatchedValue<List<Purchase>>> _loadPurchases() async {
    try {
      return WatchedValue(List.unmodifiable(await _storage.loadPurchases()));
    } on Object catch (error, stackTrace) {
      // Nothing is owned until the sync with the store answers.
      _log(error, stackTrace);
      return WatchedValue(const []);
    }
  }

  Future<WatchedValue<Affiliate?>> _loadAffiliate() async {
    try {
      return WatchedValue(await _storage.loadAffiliate());
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return WatchedValue(null);
    }
  }

  Future<void> _handleTransaction(StoreTransaction transaction) async {
    try {
      switch (transaction.status) {
        case StoreTransactionStatus.purchased:
          await _handlePurchased(transaction);
        case StoreTransactionStatus.pending:
          _finishInProgress(
            transaction.productId,
            const PendingPurchaseOutcome(),
          );
        case StoreTransactionStatus.cancelled:
          await _finishTransaction(transaction);
          _finishInProgress(
            transaction.productId,
            const CancelledPurchaseOutcome(),
          );
        case StoreTransactionStatus.failed:
          final failure = transaction.failure ?? StoreFailure.unknown;
          // An unverified purchase is never finished: the Play Store refunds
          // it, and the App Store keeps it out of what the account owns.
          if (failure != StoreFailure.unverified) {
            await _finishTransaction(transaction);
          }
          _finishInProgress(
            transaction.productId,
            await _outcomeOfFailure(failure, transaction.productId),
          );
      }
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      _finishInProgress(
        transaction.productId,
        const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
      );
    }
  }

  Future<void> _handlePurchased(StoreTransaction transaction) async {
    final purchase = _purchaseOf(transaction);
    if (purchase == null) {
      // A product no entitlement stands for: nothing to deliver.
      await _finishTransaction(transaction);
      return;
    }
    _deliveredPurchaseCount += 1;
    final purchases = await _purchases;
    final saved = await _save(
      purchases,
      _merge(purchases.value, [purchase], replacing: const {}),
    );
    // Finished only once saved, so the store delivers it again otherwise.
    if (saved) {
      await _finishTransaction(transaction);
    }
    _finishInProgress(
      transaction.productId,
      CompletedPurchaseOutcome(purchase),
    );
  }

  /// Replaces this store's purchases in the local copy with what the store
  /// says the account owns, and finishes those still unfinished. Returns the
  /// purchases afterwards.
  Future<List<Purchase>> _sync() async {
    final client = _client!;
    final deliveredBefore = _deliveredPurchaseCount;
    final owned = await client.owned();
    final purchases = await _purchases;
    final saved = await _save(
      purchases,
      _merge(
        purchases.value,
        [for (final transaction in owned) ?_purchaseOf(transaction)],
        replacing: _deliveredPurchaseCount == deliveredBefore
            ? {client.store}
            : const {},
      ),
    );
    if (saved) {
      for (final transaction in owned) {
        await _finishTransaction(transaction);
      }
    }
    return purchases.value;
  }

  Future<void> _syncOnStart() async {
    try {
      await _sync();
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
        final purchases = await _sync();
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
  void _finishInProgress(String productId, PurchaseOutcome outcome) {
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
      await _client!.finish(transaction);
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
    purchases.value = List.unmodifiable(next);
    try {
      await _storage.savePurchases(next);
      return true;
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return false;
    }
  }

  Purchase? _purchaseOf(StoreTransaction transaction) {
    if (transaction.status != StoreTransactionStatus.purchased) {
      return null;
    }
    final entitlement = Entitlement.values
        .where((entitlement) => entitlement.id == transaction.productId)
        .firstOrNull;
    if (entitlement == null) {
      return null;
    }
    final duration = policy.durations[entitlement];
    return Purchase(
      entitlement: entitlement,
      store: _client!.store,
      purchasedAt: transaction.purchasedAt,
      orderId: transaction.orderId,
      // A store that gives no date: counted from when it was delivered.
      endsAt: switch (duration) {
        final duration? => (transaction.purchasedAt ?? _now()).add(duration),
        null => null,
      },
    );
  }

  /// [current] without the purchases of the stores in [replacing], plus
  /// [added]. One purchase per entitlement and store: a later one replaces an
  /// earlier one.
  static List<Purchase> _merge(
    List<Purchase> current,
    List<Purchase> added, {
    required Set<PurchaseStore> replacing,
  }) {
    final merged = <(Entitlement, PurchaseStore), Purchase>{
      for (final purchase in current)
        if (!replacing.contains(purchase.store))
          (purchase.entitlement, purchase.store): purchase,
    };
    for (final purchase in added) {
      merged[(purchase.entitlement, purchase.store)] = purchase;
    }
    return merged.values.toList();
  }

  /// The entitlements [purchases] give at [at].
  static Set<Entitlement> _entitlementsOf(
    List<Purchase> purchases,
    DateTime at,
  ) => {
    for (final purchase in purchases)
      if (purchase.isActiveAt(at)) purchase.entitlement,
  };

  static Future<void> _closeWatched<T>(Future<WatchedValue<T>> loading) async {
    await (await loading).close();
  }

  static void _log(Object error, [StackTrace? stackTrace]) {
    developer.log(
      'Entitlement step failed',
      name: 'entitlement_repository',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

final class _PurchaseInProgress {
  _PurchaseInProgress(this.productId);

  final String productId;
  final Completer<PurchaseOutcome> outcome = Completer();
}
