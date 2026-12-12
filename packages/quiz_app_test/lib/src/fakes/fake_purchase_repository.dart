import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// A [PurchaseRepository] in memory, with the same contract: watches emit the
/// current value first, then each change; [buy] and [applyAffiliateCode]
/// never throw.
///
/// By default the store sells Premium at [premiumOffer] (9,99 €), the user
/// owns nothing, every purchase completes and no affiliate code is known.
class FakePurchaseRepository implements PurchaseRepository {
  FakePurchaseRepository({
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
       _affiliate = WatchedValue(affiliate);

  /// A repository that is closed when the current test ends.
  factory FakePurchaseRepository.closedAfterTest({
    List<Purchase> purchases = const [],
    Map<Entitlement, PurchaseOffer>? offers,
    Map<String, PurchaseOffer> discountedOffers = const {},
    Map<String, Affiliate> affiliates = const {},
    Affiliate? affiliate,
    PurchaseStore store = PurchaseStore.playStore,
    bool storeAvailable = true,
    List<Purchase>? restorablePurchases,
  }) {
    final repository = FakePurchaseRepository(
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

  final WatchedValue<List<Purchase>> _purchases;
  final WatchedValue<Affiliate?> _affiliate;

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

  @override
  Future<Set<Entitlement>> current() async => _owned();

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
    await Future.wait([_purchases.close(), _affiliate.close()]);
  }

  Set<Entitlement> _owned() => {
    for (final purchase in purchases) purchase.entitlement,
  };

  void _checkStoreAvailable() {
    if (!storeAvailable) {
      throw const PurchaseStoreUnavailableException();
    }
  }
}
