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
        FeatureAvailability.of(const AllowedFeatureDecision()),
        const FeatureAvailable(),
      );
      expect(
        FeatureAvailability.of(
          const AllowedFeatureDecision(
            remaining: 2,
            limit: 3,
            unlocks: premiumUnlock,
          ),
        ),
        const FeatureAvailable(remaining: 2, limit: 3),
      );
    });

    test('a denied action that can be unlocked offers it', () {
      expect(
        FeatureAvailability.of(
          const DeniedFeatureDecision(
            FeatureDenialReason.usageLimitReached,
            unlocks: premiumUnlock,
          ),
        ),
        const FeatureLocked(offer: Entitlement.premium),
      );
    });

    test('a denied action that nothing unlocks is hidden', () {
      expect(
        FeatureAvailability.of(
          const DeniedFeatureDecision(FeatureDenialReason.locked),
        ),
        isNull,
      );
    });

    test('a partial decision is not for actions', () {
      expect(
        () => FeatureAvailability.of(const PartialFeatureDecision(3)),
        throwsArgumentError,
      );
    });
  });
}
