import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/feature_limits/cubit/feature_limits_cubit.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group(FeatureLimitsCubit, () {
    const policy = FeaturePolicy(
      free: {Feature.officialExam: UsageLimitFeatureRule(3)},
      grants: {
        Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
      },
    );
    final at = FakeEntitlementRepository.useTime;

    test('starts loading, then shows the usage of every feature', () async {
      final cubit = FeatureLimitsCubit(
        entitlementRepository: FakeEntitlementRepository.closedAfterTest(
          policy: policy,
          uses: {
            Feature.officialExam: [at],
          },
        ),
      );
      addTearDown(cubit.close);
      expect(cubit.state, const AsyncState<FeatureLimits>.loading());

      cubit.watch();
      await pumpEventQueue();

      expect(
        cubit.state,
        AsyncState.data(
          FeatureLimits(
            usages: {
              Feature.officialExam: const FeatureUsage(
                rule: UsageLimitFeatureRule(3),
                used: 1,
              ),
              Feature.simulacro: const FeatureUsage(
                rule: UnlimitedFeatureRule(),
                used: 0,
              ),
              Feature.customPreset: const FeatureUsage(
                rule: UnlimitedFeatureRule(),
                used: 0,
              ),
              Feature.fullSearch: const FeatureUsage(
                rule: UnlimitedFeatureRule(),
                used: 0,
              ),
            },
            at: at,
          ),
        ),
      );
    });

    test('follows a use and the developer override', () async {
      final repository = FakeEntitlementRepository.closedAfterTest(
        policy: policy,
      );
      final cubit = FeatureLimitsCubit(entitlementRepository: repository)
        ..watch();
      addTearDown(cubit.close);
      FeatureUsage officialExam() => (cubit.state as AsyncData<FeatureLimits>)
          .value
          .usages[Feature.officialExam]!;

      await repository.use(Feature.officialExam);
      await pumpEventQueue();
      expect(officialExam().used, 1);

      await repository.setOverride({Entitlement.premium});
      await pumpEventQueue();
      expect(officialExam().rule, const UnlimitedFeatureRule());
    });

    test('fails when the access fails, and loads again on retry', () async {
      final error = StateError('unreadable');
      final repository = FakeEntitlementRepository.closedAfterTest()
        ..accessError = error;
      final cubit = FeatureLimitsCubit(entitlementRepository: repository)
        ..watch();
      addTearDown(cubit.close);
      await pumpEventQueue();
      expect(cubit.state, AsyncState<FeatureLimits>.failure(error));

      repository.accessError = null;
      cubit.watch();
      expect(cubit.state, const AsyncState<FeatureLimits>.loading());
      await pumpEventQueue();
      expect(cubit.state, isA<AsyncData<FeatureLimits>>());
    });
  });
}
