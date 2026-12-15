import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/shared/feature_availability.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group(FeatureAvailability, () {
    const premiumUnlock = [
      FeatureUnlock(
        entitlement: Entitlement.premium,
        rule: UnlimitedFeatureRule(),
      ),
    ];

    test('an allowed action is available, with its counted uses', () {
      expect(
        FeatureAvailability.of(
          const AllowedFeatureDecision(),
          feature: Feature.officialExam,
        ),
        const FeatureAvailable(),
      );
      expect(
        FeatureAvailability.of(
          const AllowedFeatureDecision(
            remaining: 2,
            limit: 3,
            unlocks: premiumUnlock,
          ),
          feature: Feature.officialExam,
        ),
        const FeatureAvailable(remaining: 2, limit: 3),
      );
    });

    test('an action the user bought says what allows it', () {
      expect(
        FeatureAvailability.of(
          const AllowedFeatureDecision(grantedBy: Entitlement.premium),
          feature: Feature.customPreset,
        ),
        const FeatureAvailable(grantedBy: Entitlement.premium),
      );
    });

    test(
      'marks as paid what is locked, counted or bought, not what is free',
      () {
        expect(const FeatureAvailable().isPaidFeature, isFalse);
        expect(
          const FeatureAvailable(remaining: 2, limit: 3).isPaidFeature,
          isTrue,
        );
        expect(
          const FeatureAvailable(grantedBy: Entitlement.premium).isPaidFeature,
          isTrue,
        );
        expect(
          const FeatureLocked(
            feature: Feature.customPreset,
            entitlement: Entitlement.premium,
          ).isPaidFeature,
          isTrue,
        );
      },
    );

    test('a denied action that can be unlocked offers it', () {
      expect(
        FeatureAvailability.of(
          const DeniedFeatureDecision(
            FeatureDenialReason.usageLimitReached,
            limit: 3,
            unlocks: premiumUnlock,
          ),
          feature: Feature.officialExam,
        ),
        const FeatureLocked(
          feature: Feature.officialExam,
          entitlement: Entitlement.premium,
          spentLimit: 3,
        ),
      );
    });

    test('a denied action that nothing unlocks is hidden', () {
      expect(
        FeatureAvailability.of(
          const DeniedFeatureDecision(FeatureDenialReason.locked),
          feature: Feature.officialExam,
        ),
        isNull,
      );
    });

    test('a partial decision is not for actions', () {
      expect(
        () => FeatureAvailability.of(
          const PartialFeatureDecision(3),
          feature: Feature.officialExam,
        ),
        throwsArgumentError,
      );
    });
  });
}
