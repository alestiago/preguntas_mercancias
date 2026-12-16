import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

Future<Set<Entitlement>> _owned(EntitlementRepository repository) async =>
    (await repository.watchAccess().first).owned;

void main() {
  group('FakeEntitlementRepository', () {
    test('allows everything by default and records nothing', () async {
      final repository = FakeEntitlementRepository.closedAfterTest();

      expect(
        await repository.use(Feature.officialExam),
        const AllowedFeatureDecision(),
      );
      expect(repository.uses, isEmpty);
      expect(repository.usedFeatures, [Feature.officialExam]);
    });

    test("counts uses under the app's policy", () async {
      final repository = FakeEntitlementRepository.closedAfterTest(
        policy: const FeaturePolicy(
          free: {Feature.officialExam: UsageLimitFeatureRule(1)},
        ),
      );
      final accesses = repository.watchAccess().take(2).toList();

      expect(
        await repository.use(Feature.officialExam),
        isA<AllowedFeatureDecision>(),
      );
      expect(
        await repository.use(Feature.officialExam),
        isA<DeniedFeatureDecision>(),
      );
      expect(repository.uses, {
        Feature.officialExam: [FakeEntitlementRepository.useTime],
      });
      expect(
        (await accesses).map(
          (access) => access.decide(Feature.officialExam).runtimeType,
        ),
        [AllowedFeatureDecision, DeniedFeatureDecision],
      );
    });

    test('the override replaces the purchases', () async {
      final repository = FakeEntitlementRepository.closedAfterTest();

      await repository.setOverride({Entitlement.premium});

      expect(await _owned(repository), {Entitlement.premium});
      expect(await repository.watchOverride().first, {Entitlement.premium});

      repository.overrideWriteError = StateError('full');
      await expectLater(repository.setOverride(null), throwsStateError);
      expect(repository.entitlementOverride, {Entitlement.premium});
    });

    test('sells Premium at the regular price by default', () async {
      final repository = FakeEntitlementRepository.closedAfterTest();

      expect(
        await repository.offerFor(Entitlement.premium),
        FakeEntitlementRepository.premiumOffer,
      );
      expect(await _owned(repository), isEmpty);
    });

    test('a completed purchase is owned and watched', () async {
      final repository = FakeEntitlementRepository.closedAfterTest();
      final watched = repository.watchPurchases().take(2).toList();

      final outcome = await repository.buy(
        FakeEntitlementRepository.premiumOffer,
      );

      expect(outcome, isA<CompletedPurchaseOutcome>());
      expect(await _owned(repository), {Entitlement.premium});
      expect((await watched).map((purchases) => purchases.length), [0, 1]);
    });

    test('a cancelled purchase changes nothing', () async {
      final repository = FakeEntitlementRepository.closedAfterTest()
        ..nextOutcome = const CancelledPurchaseOutcome();

      final outcome = await repository.buy(
        FakeEntitlementRepository.premiumOffer,
      );

      expect(outcome, const CancelledPurchaseOutcome());
      expect(repository.purchases, isEmpty);
      expect(repository.nextOutcome, isNull);
    });

    test('without the store, it throws or fails', () async {
      final repository = FakeEntitlementRepository.closedAfterTest(
        storeAvailable: false,
      );

      await expectLater(
        repository.offerFor(Entitlement.premium),
        throwsA(isA<StoreUnavailableException>()),
      );
      await expectLater(
        repository.restore(),
        throwsA(isA<StoreUnavailableException>()),
      );
      expect(
        await repository.buy(FakeEntitlementRepository.premiumOffer),
        const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
      );
    });

    test('restore replaces the purchases with what the store has', () async {
      const restored = Purchase(
        entitlement: Entitlement.premium,
        store: StorePlatform.playStore,
      );
      final repository = FakeEntitlementRepository.closedAfterTest(
        restorablePurchases: [restored],
      );

      expect(await repository.restore(), {Entitlement.premium});
      expect(repository.purchases, [restored]);
      expect(repository.restoreCallCount, 1);
    });
  });
}
