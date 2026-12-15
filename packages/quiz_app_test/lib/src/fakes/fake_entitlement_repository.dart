import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// An [EntitlementRepository] in memory, with the same contract: watches emit
/// the current value first, then each change; [buy], [use] and
/// [applyAffiliateCode] never throw.
///
/// By default everything is unlimited ([FeaturePolicy.unrestricted]), the
/// store sells Premium at [premiumOffer] (9,99 €), the user owns nothing,
/// every purchase completes and no affiliate code is known. Access is decided
/// by the real [FeatureAccess], so a test can pass an app's [policy]. The
/// developer override always applies, as in a debug build.
class FakeEntitlementRepository implements EntitlementRepository {
  FakeEntitlementRepository({
    this.policy = FeaturePolicy.unrestricted,
    Map<Feature, List<DateTime>> uses = const {},
    Set<Entitlement>? entitlementOverride,
    List<Purchase> purchases = const [],
    Map<Entitlement, PurchaseOffer>? offers,
    this.discountedOffers = const {},
    this.affiliates = const {},
    Affiliate? affiliate,
    this.store = PurchaseStore.playStore,
    this.storeAvailable = true,
    this.restorablePurchases,
  }) : offers = offers ?? {Entitlement.premium: premiumOffer},
       _purchases = WatchedValue(List.unmodifiable(purchases)),
       _affiliate = WatchedValue(affiliate),
       _uses = WatchedValue(Map.unmodifiable(uses)),
       _override = WatchedValue(entitlementOverride);

  /// A repository that is closed when the current test ends.
  factory FakeEntitlementRepository.closedAfterTest({
    FeaturePolicy policy = FeaturePolicy.unrestricted,
    Map<Feature, List<DateTime>> uses = const {},
    Set<Entitlement>? entitlementOverride,
    List<Purchase> purchases = const [],
    Map<Entitlement, PurchaseOffer>? offers,
    Map<String, PurchaseOffer> discountedOffers = const {},
    Map<String, Affiliate> affiliates = const {},
    Affiliate? affiliate,
    PurchaseStore store = PurchaseStore.playStore,
    bool storeAvailable = true,
    List<Purchase>? restorablePurchases,
  }) {
    final repository = FakeEntitlementRepository(
      policy: policy,
      uses: uses,
      entitlementOverride: entitlementOverride,
      purchases: purchases,
      offers: offers,
      discountedOffers: discountedOffers,
      affiliates: affiliates,
      affiliate: affiliate,
      store: store,
      storeAvailable: storeAvailable,
      restorablePurchases: restorablePurchases,
    );
    addTearDown(repository.close);
    return repository;
  }

  /// Premium at its regular price, 9,99 €.
  static final premiumOffer = PurchaseOffer(
    id: 'premium',
    entitlement: Entitlement.premium,
    price: const StorePrice(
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
  final WatchedValue<Affiliate?> _affiliate;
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

  /// The offer [offerFor] returns while an affiliate code is applied, keyed by
  /// the code. A code with none here gets the regular offer with its
  /// affiliate, as where the store applies the discount in its own sheet.
  Map<String, PurchaseOffer> discountedOffers;

  /// The codes [applyAffiliateCode] knows, keyed by their canonical form.
  Map<String, Affiliate> affiliates;

  /// The store a completed purchase is paid at.
  PurchaseStore store;

  /// When false, the store can't be reached: [offerFor] and [restore] throw a
  /// [PurchaseStoreUnavailableException], [applyAffiliateCode] can't check,
  /// and [buy] fails.
  bool storeAvailable;

  /// What [restore] finds at the store. Null finds what the user already has.
  List<Purchase>? restorablePurchases;

  /// What the next [buy] ends in, used once. Null completes the purchase. A
  /// [CompletedPurchaseOutcome] adds its purchase; any other changes nothing.
  PurchaseOutcome? nextOutcome;

  /// Every offer passed to [buy], oldest first.
  final List<PurchaseOffer> boughtOffers = [];

  /// Every code passed to [applyAffiliateCode], as given, oldest first.
  final List<String> checkedCodes = [];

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

  /// The affiliate whose code is applied, or null.
  Affiliate? get affiliate => _affiliate.value;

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
    final (:decision, :after) = _access(
      purchases: purchases,
      uses: uses,
      entitlementOverride: entitlementOverride,
    ).use(feature);
    if (after != null) {
      _uses.value = after.uses;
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
    final regular = offers[entitlement];
    if (regular == null) {
      return null;
    }
    final affiliate = this.affiliate;
    if (affiliate == null) {
      return regular;
    }
    final discounted = discountedOffers[affiliate.code];
    if (discounted != null && discounted.entitlement == entitlement) {
      return discounted;
    }
    return PurchaseOffer(
      id: regular.id,
      entitlement: regular.entitlement,
      price: regular.price,
      affiliate: affiliate,
    );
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
      endsAt: policy.expirationFor(offer.entitlement, purchaseTime),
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
    return _owned();
  }

  @override
  Future<AffiliateCodeCheck> applyAffiliateCode(String code) async {
    checkedCodes.add(code);
    if (!storeAvailable) {
      return const UnavailableAffiliateCodeCheck();
    }
    final affiliate = affiliates[code.trim().toUpperCase()];
    if (affiliate == null) {
      return const UnknownAffiliateCodeCheck();
    }
    _affiliate.value = affiliate;
    return ValidAffiliateCodeCheck(affiliate);
  }

  @override
  Stream<Affiliate?> watchAffiliate() => _affiliate.watch();

  @override
  Future<void> removeAffiliateCode() async {
    _affiliate.value = null;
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
    for (final watched in [_purchases, _affiliate, _uses, _override]) {
      unawaited(watched.close());
    }
  }

  FeatureAccess _access({
    required List<Purchase> purchases,
    required Map<Feature, List<DateTime>> uses,
    required Set<Entitlement>? entitlementOverride,
  }) => FeatureAccess(
    policy: policy,
    owned: entitlementOverride ?? _ownedFrom(purchases),
    uses: uses,
    at: useTime,
  );

  Set<Entitlement> _owned() => _ownedFrom(purchases);

  /// What [purchases] give at [useTime]: an ended one gives nothing, as in
  /// the real repository.
  static Set<Entitlement> _ownedFrom(List<Purchase> purchases) => {
    for (final purchase in purchases)
      if (purchase.isActiveAt(useTime)) purchase.entitlement,
  };

  void _checkStoreAvailable() {
    if (!storeAvailable) {
      throw const PurchaseStoreUnavailableException();
    }
  }
}
