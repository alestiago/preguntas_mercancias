import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// An [EntitlementRepository] in memory, with the same contract: watches emit
/// the current value first, then each change; [buy] and [use] never throw.
///
/// By default everything is unlimited ([FeaturePolicy.unrestricted]), the
/// store sells Premium at [premiumOffer] (9,99 €), the user owns nothing and
/// every purchase completes. The rules are the real ones: what the purchases
/// give ([entitlementsOf]) and whether a use is recorded
/// ([FeatureAccess.use]), so a test can pass an app's [policy]. The
/// developer override always applies, as in a debug build.
///
/// It isn't `StoreEntitlementRepository` over fake clients because widget
/// tests run in fake time: the real one keeps a timer until the next
/// purchase ends, which fails a test that ends with it pending, and tests
/// here choose each outcome of [buy] directly ([nextOutcome]).
class FakeEntitlementRepository implements EntitlementRepository {
  FakeEntitlementRepository({
    this.policy = FeaturePolicy.unrestricted,
    Map<Feature, List<DateTime>> uses = const {},
    Set<Entitlement>? entitlementOverride,
    List<Purchase> purchases = const [],
    Map<Entitlement, PurchaseOffer>? offers,
    this.store = StorePlatform.playStore,
    this.storeAvailable = true,
    this.restorablePurchases,
  }) : offers = offers ?? {Entitlement.premium: premiumOffer},
       _purchases = WatchedValue(List.unmodifiable(purchases)),
       _uses = WatchedValue(Map.unmodifiable(uses)),
       _override = WatchedValue(entitlementOverride);

  /// A repository that is closed when the current test ends.
  factory FakeEntitlementRepository.closedAfterTest({
    FeaturePolicy policy = FeaturePolicy.unrestricted,
    Map<Feature, List<DateTime>> uses = const {},
    Set<Entitlement>? entitlementOverride,
    List<Purchase> purchases = const [],
    Map<Entitlement, PurchaseOffer>? offers,
    StorePlatform store = StorePlatform.playStore,
    bool storeAvailable = true,
    List<Purchase>? restorablePurchases,
  }) {
    final repository = FakeEntitlementRepository(
      policy: policy,
      uses: uses,
      entitlementOverride: entitlementOverride,
      purchases: purchases,
      offers: offers,
      store: store,
      storeAvailable: storeAvailable,
      restorablePurchases: restorablePurchases,
    );
    addTearDown(repository.close);
    return repository;
  }

  /// Premium at its regular price, 9,99 €.
  static const premiumOffer = PurchaseOffer(
    id: 'premium',
    entitlement: Entitlement.premium,
    price: StorePrice(
      formatted: '9,99 €',
      amountMicros: 9990000,
      currencyCode: 'EUR',
    ),
  );

  /// When a purchase completes without [nextOutcome]: fixed, so screenshots
  /// stay comparable.
  static final purchaseTime = DateTime(2026, 12, 3, 18, 42);

  /// When every use happens, and the moment access is decided for: fixed,
  /// so screenshots stay comparable.
  static final useTime = DateTime(2026, 12, 3, 18, 42);

  final WatchedValue<List<Purchase>> _purchases;
  final WatchedValue<Map<Feature, List<DateTime>>> _uses;
  final WatchedValue<Set<Entitlement>?> _override;

  /// The app's rules.
  final FeaturePolicy policy;

  /// Every feature passed to [use], allowed or not, oldest first.
  final List<Feature> usedFeatures = [];

  /// When set, [setOverride] throws this error without storing.
  Object? overrideWriteError;

  /// When set, [watchAccess] emits this error instead of the access.
  Object? accessError;

  /// What the store sells, at the regular price.
  Map<Entitlement, PurchaseOffer> offers;

  /// The store a completed purchase is paid at.
  StorePlatform store;

  /// When false, the store can't be reached: [offerFor] and [restore] throw a
  /// [StoreUnavailableException], and [buy] fails.
  bool storeAvailable;

  /// What [restore] finds at the store. Null finds what the user already has.
  List<Purchase>? restorablePurchases;

  /// What the next [buy] ends in, used once. Null completes the purchase. A
  /// [CompletedPurchaseOutcome] adds its purchase; any other changes nothing.
  PurchaseOutcome? nextOutcome;

  /// Every offer passed to [buy], oldest first.
  final List<PurchaseOffer> boughtOffers = [];

  int refreshAccessCallCount = 0;

  @override
  Future<void> refreshAccess() async {
    refreshAccessCallCount++;
    _purchases.value = purchases;
  }

  int restoreCallCount = 0;
  int closeCallCount = 0;

  /// What the user bought. Tests read it to assert what was saved: awaiting a
  /// watch in a widget test's fake time never ends.
  List<Purchase> get purchases => _purchases.value;

  /// Replaces what the user bought, as a sync with the store would, and
  /// tells the watchers.
  set purchases(List<Purchase> purchases) =>
      _purchases.value = List.unmodifiable(purchases);

  /// The uses recorded, by feature. Tests read it to assert what was saved.
  Map<Feature, List<DateTime>> get uses => _uses.value;

  /// The developer override, or null.
  Set<Entitlement>? get entitlementOverride => _override.value;

  @override
  Stream<FeatureAccess> watchAccess() => accessError != null
      ? Stream.error(accessError!)
      : Rx.combineLatest3(
          _purchases.watch(),
          _uses.watch(),
          _override.watch(),
          (purchases, uses, entitlementOverride) => _access(
            purchases: purchases,
            uses: uses,
            entitlementOverride: entitlementOverride,
          ),
        );

  @override
  Future<FeatureDecision> use(Feature feature) async {
    usedFeatures.add(feature);
    final (:decision, :recordsUse) = _access(
      purchases: purchases,
      uses: uses,
      entitlementOverride: entitlementOverride,
    ).use(feature);
    if (recordsUse) {
      _uses.value = Map.unmodifiable({
        ...uses,
        feature: [...?uses[feature], useTime],
      });
    }
    return decision;
  }

  @override
  Stream<Set<Entitlement>?> watchOverride() => _override.watch();

  @override
  Future<void> setOverride(Set<Entitlement>? entitlements) async {
    if (overrideWriteError case final error?) {
      throw error;
    }
    _override.value = entitlements;
  }

  @override
  Stream<List<Purchase>> watchPurchases() => _purchases.watch();

  @override
  Future<PurchaseOffer?> offerFor(Entitlement entitlement) async {
    _checkStoreAvailable();
    return offers[entitlement];
  }

  @override
  Future<PurchaseOutcome> buy(PurchaseOffer offer) async {
    boughtOffers.add(offer);
    final outcome = nextOutcome;
    nextOutcome = null;
    if (outcome != null) {
      if (outcome case CompletedPurchaseOutcome(:final purchase)) {
        purchases = [...purchases, purchase];
      }
      return outcome;
    }
    if (!storeAvailable) {
      return const FailedPurchaseOutcome(
        PurchaseFailureReason.storeUnavailable,
      );
    }
    final purchase = Purchase(
      entitlement: offer.entitlement,
      store: store,
      purchasedAt: purchaseTime,
      orderId: 'GPA.0000-0000-0000-0000${boughtOffers.length}',
      endsAt: policy.endsAtFor(offer.entitlement, purchaseTime),
    );
    purchases = [...purchases, purchase];
    return CompletedPurchaseOutcome(purchase);
  }

  @override
  Future<Set<Entitlement>> restore() async {
    restoreCallCount += 1;
    _checkStoreAvailable();
    if (restorablePurchases case final found?) {
      purchases = found;
    }
    return entitlementsOf(purchases, useTime);
  }

  /// Gives [error] to the watchers of [watchPurchases], as a failed read of
  /// the local copy would.
  void emitPurchasesError(Object error, [StackTrace? stackTrace]) {
    _purchases.addError(error, stackTrace);
  }

  @override
  Future<void> close() async {
    closeCallCount += 1;
    // Not awaited, as in the other fakes: a close made inside a widget test's
    // fake time never completes there, and the test's own teardown closes
    // the repository a second time.
    unawaited(_purchases.close());
    unawaited(_uses.close());
    unawaited(_override.close());
  }

  FeatureAccess _access({
    required List<Purchase> purchases,
    required Map<Feature, List<DateTime>> uses,
    required Set<Entitlement>? entitlementOverride,
  }) => FeatureAccess(
    policy: policy,
    owned: entitlementOverride ?? entitlementsOf(purchases, useTime),
    uses: uses,
    at: useTime,
  );

  void _checkStoreAvailable() {
    if (!storeAvailable) {
      throw const StoreUnavailableException();
    }
  }
}
