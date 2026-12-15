import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/premium/cubit/premium_cubit.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// Three official exams free; Premium makes them and the presets unlimited,
/// for a year.
const _policy = FeaturePolicy(
  free: {
    Feature.officialExam: UsageLimitFeatureRule(3),
    Feature.customPreset: LockedFeatureRule(),
  },
  grants: {
    Entitlement.premium: {
      Feature.customPreset: UnlimitedFeatureRule(),
      Feature.officialExam: UnlimitedFeatureRule(),
      // Free already: not a reason to buy.
      Feature.simulacro: UnlimitedFeatureRule(),
      Feature.fullSearch: LockedFeatureRule(),
    },
  },
  durations: {Entitlement.premium: Duration(days: 365)},
);

void main() {
  late FakeEntitlementRepository entitlements;

  setUp(() {
    entitlements = FakeEntitlementRepository.closedAfterTest(
      policy: _policy,
      uses: {Feature.officialExam: List.filled(3, DateTime(2026, 12, 1))},
    );
  });

  Future<PremiumCubit> watching({
    Feature feature = Feature.officialExam,
  }) async {
    final cubit = PremiumCubit(
      entitlementRepository: entitlements,
      feature: feature,
    )..watch();
    addTearDown(cubit.close);
    await pumpEventQueue();
    return cubit;
  }

  test('says what Premium gives, its price, and until when', () async {
    final cubit = await watching();

    expect(
      cubit.state,
      PremiumState(
        feature: Feature.officialExam,
        benefits: const [Feature.officialExam, Feature.customPreset],
        // A year from now: the moment the access answers for.
        endsAt: FakeEntitlementRepository.useTime.add(
          const Duration(days: 365),
        ),
        offerStatus: PremiumOfferStatus.ready,
        price: '9,99 €',
      ),
    );
    expect(cubit.state.canBuy, isTrue);
  });

  test('puts the feature the user tried first', () async {
    final cubit = await watching(feature: Feature.customPreset);

    expect(cubit.state.benefits, [Feature.customPreset, Feature.officialExam]);
  });

  test('has no end date when the policy says Premium never ends', () async {
    entitlements = FakeEntitlementRepository.closedAfterTest(
      policy: FeaturePolicy(free: _policy.free, grants: _policy.grants),
    );

    final cubit = await watching();

    expect(cubit.state.endsAt, isNull);
  });

  test('a purchase unlocks the feature', () async {
    final cubit = await watching();

    await cubit.buy();
    await pumpEventQueue();

    expect(entitlements.boughtOffers, [FakeEntitlementRepository.premiumOffer]);
    expect(cubit.state.isUnlocked, isTrue);
    expect(cubit.state.purchaseStatus, PremiumPurchaseStatus.idle);
  });

  test(
    'unlocks without a purchase too, as with the developer override',
    () async {
      final cubit = await watching();

      await entitlements.setOverride({Entitlement.premium});
      await pumpEventQueue();

      expect(cubit.state.isUnlocked, isTrue);
    },
  );

  test('a cancelled purchase changes nothing', () async {
    final cubit = await watching();
    entitlements.nextOutcome = const CancelledPurchaseOutcome();

    await cubit.buy();
    await pumpEventQueue();

    expect(cubit.state.isUnlocked, isFalse);
    expect(cubit.state.purchaseStatus, PremiumPurchaseStatus.idle);
  });

  test('says when the payment finishes later', () async {
    final cubit = await watching();
    entitlements.nextOutcome = const PendingPurchaseOutcome();

    await cubit.buy();

    expect(cubit.state.purchaseStatus, PremiumPurchaseStatus.pending);
    expect(cubit.state.isUnlocked, isFalse);
  });

  test('says why a purchase failed', () async {
    final cubit = await watching();
    const cases = {
      PurchaseFailureReason.storeUnavailable:
          PremiumPurchaseStatus.storeUnavailable,
      PurchaseFailureReason.paymentNotAllowed:
          PremiumPurchaseStatus.paymentNotAllowed,
      PurchaseFailureReason.unknown: PremiumPurchaseStatus.failed,
    };

    for (final MapEntry(key: reason, value: status) in cases.entries) {
      entitlements.nextOutcome = FailedPurchaseOutcome(reason);
      await cubit.buy();
      expect(cubit.state.purchaseStatus, status, reason: '$reason');
    }
  });

  test('asks for the price again when the offer expired', () async {
    final cubit = await watching();
    final newOffer = PurchaseOffer(
      id: 'premium',
      entitlement: Entitlement.premium,
      price: const StorePrice(
        formatted: '12,99 €',
        amountMicros: 12990000,
        currencyCode: 'EUR',
      ),
    );
    entitlements
      ..nextOutcome = const FailedPurchaseOutcome(
        PurchaseFailureReason.offerUnavailable,
      )
      ..offers = {Entitlement.premium: newOffer};

    await cubit.buy();

    expect(cubit.state.price, '12,99 €');
    expect(cubit.state.purchaseStatus, PremiumPurchaseStatus.failed);

    entitlements.nextOutcome = null;
    await cubit.buy();
    expect(entitlements.boughtOffers.last, newOffer);
  });

  test('nothing to buy where the store does not sell it', () async {
    entitlements.offers = {};
    final cubit = await watching();

    expect(cubit.state.offerStatus, PremiumOfferStatus.notForSale);
    expect(cubit.state.price, isNull);
    expect(cubit.state.canBuy, isFalse);

    await cubit.buy();
    expect(entitlements.boughtOffers, isEmpty);
  });

  test('offers to try again when the store is unreachable', () async {
    entitlements.storeAvailable = false;
    final cubit = await watching();
    expect(cubit.state.offerStatus, PremiumOfferStatus.storeUnavailable);

    entitlements.storeAvailable = true;
    await cubit.loadOffer();

    expect(cubit.state.offerStatus, PremiumOfferStatus.ready);
    expect(cubit.state.price, '9,99 €');
  });
}
