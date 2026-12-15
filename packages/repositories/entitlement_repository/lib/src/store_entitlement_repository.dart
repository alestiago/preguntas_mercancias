import 'dart:async';
import 'dart:developer' as developer;

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'client/purchase_client.dart';
import 'entitlement_repository.dart';
import 'models/affiliate.dart';
import 'models/purchase.dart';
import 'models/purchase_offer.dart';
import 'models/purchase_outcome.dart';
import 'purchases/purchase_coordinator.dart';
import 'purchases/purchase_reconciler.dart';
import 'storage/entitlement_storage.dart';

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
    _purchases = _loadWatched<List<Purchase>>(
      () async => List.unmodifiable(await _storage.loadPurchases()),
      const [],
    );
    _affiliate = _loadWatched(_storage.loadAffiliate, null);
    _uses = _loadWatched(_storage.loadFeatureUses, const {});
    _override = _loadWatched(_storage.loadOverride, null);
    _expirationWatch = watchPurchases().listen(_scheduleExpiration);
    if (client != null) {
      _coordinator = PurchaseCoordinator(
        client: client,
        reconciler: PurchaseReconciler(client.store, policy),
        storage: _storage,
        purchases: _purchases,
        now: _now,
        log: _log,
      );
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
  PurchaseCoordinator? _coordinator;
  late final StreamSubscription<List<Purchase>> _expirationWatch;
  Timer? _expirationTimer;
  bool _closed = false;

  void _scheduleExpiration(List<Purchase> purchases) {
    _expirationTimer?.cancel();
    if (_closed) return;
    final now = _now();
    DateTime? next;
    for (final purchase in purchases) {
      final end = purchase.endsAt;
      if (end != null &&
          end.isAfter(now) &&
          (next == null || end.isBefore(next))) {
        next = end;
      }
    }
    if (next == null) return;
    // Browser timers have a signed 32-bit millisecond limit.
    const maxDelay = Duration(days: 24);
    final delay = next.difference(now);
    _expirationTimer = Timer(
      delay > maxDelay ? maxDelay : delay,
      refreshAccess,
    );
  }

  @override
  Future<void> refreshAccess() async {
    final purchases = await _purchases;
    // Republish so both access and the receipt in Settings re-read the time.
    if (!_closed) {
      final current = purchases.value;
      purchases.value = current;
    }
  }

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
    // The applied code accompanies the regular price until C04 and C05.
    return PurchaseOffer(
      id: product.id,
      entitlement: entitlement,
      price: product.price,
      affiliate: (await _affiliate).value,
    );
  }

  @override
  Future<PurchaseOutcome> buy(PurchaseOffer offer) async {
    final coordinator = _coordinator;
    if (coordinator == null) {
      return const FailedPurchaseOutcome(
        PurchaseFailureReason.storeUnavailable,
      );
    }
    return coordinator.buy(offer.id);
  }

  @override
  Future<Set<Entitlement>> restore() async {
    final coordinator = _coordinator;
    final purchases = coordinator == null
        ? (await _purchases).value
        : await coordinator.sync();
    return _entitlementsOf(purchases, _now());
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
    _closed = true;
    _expirationTimer?.cancel();
    await Future.wait([
      _expirationWatch.cancel(),
      if (_coordinator case final coordinator?) coordinator.close(),
    ]);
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
    final at = _now();
    return FeatureAccess(
      policy: policy,
      owned:
          (allowsOverride ? override : null) ?? _entitlementsOf(purchases, at),
      uses: uses,
      at: at,
    );
  }

  static Future<WatchedValue<T>> _loadWatched<T>(
    Future<T> Function() load,
    T fallback,
  ) async {
    try {
      return WatchedValue(await load());
    } on Object catch (error, stackTrace) {
      _log(error, stackTrace);
      return WatchedValue(fallback);
    }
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
