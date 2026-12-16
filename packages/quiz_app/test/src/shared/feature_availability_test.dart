import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/shared/feature_availability.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group(FeatureAvailability, () {
    final at = DateTime(2026, 12, 3, 18, 42);

    /// Three official exams for free, unlimited with Premium.
    FeatureAccess threeFree({
      int used = 0,
      Set<Entitlement> owned = const {},
    }) => FeatureAccess(
      policy: const FeaturePolicy(
        free: {Feature.officialExam: UsageLimitFeatureRule(3)},
        grants: {
          Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
        },
      ),
      owned: owned,
      uses: {
        Feature.officialExam: [for (var i = 0; i < used; i++) at],
      },
      at: at,
    );

    test('an unlimited action is available', () {
      expect(
        FeatureAvailability.of(
          FeatureAccess.unrestricted(at),
          Feature.officialExam,
        ),
        const FeatureAvailable(),
      );
    });

    test('a counted action is available, with its uses left', () {
      expect(
        FeatureAvailability.of(threeFree(used: 1), Feature.officialExam),
        const FeatureAvailable(remaining: 2, limit: 3),
      );
    });

    test('an action the user bought says what allows it', () {
      expect(
        FeatureAvailability.of(
          threeFree(owned: {Entitlement.premium}),
          Feature.officialExam,
        ),
        const FeatureAvailable(grantedBy: Entitlement.premium),
      );
    });

    test(
      'shows as Premium what is locked, counted or bought, not what is free',
      () {
        expect(const FeatureAvailable().isPremiumAction, isFalse);
        expect(
          const FeatureAvailable(remaining: 2, limit: 3).isPremiumAction,
          isTrue,
        );
        expect(
          const FeatureAvailable(grantedBy: Entitlement.premium)
              .isPremiumAction,
          isTrue,
        );
        expect(
          const FeatureLocked(
            feature: Feature.customPreset,
            entitlement: Entitlement.premium,
          ).isPremiumAction,
          isTrue,
        );
      },
    );

    test('a denied action that can be unlocked offers it', () {
      expect(
        FeatureAvailability.of(threeFree(used: 3), Feature.officialExam),
        const FeatureLocked(
          feature: Feature.officialExam,
          entitlement: Entitlement.premium,
          spentLimit: 3,
        ),
      );
    });

    test('a denied action that nothing unlocks is hidden', () {
      final turnedOff = FeatureAccess(
        policy: const FeaturePolicy(
          free: {Feature.officialExam: LockedFeatureRule()},
        ),
        owned: const {},
        uses: const {},
        at: at,
      );

      expect(FeatureAvailability.of(turnedOff, Feature.officialExam), isNull);
    });

    test('a partial decision is not for actions', () {
      final preview = FeatureAccess(
        policy: const FeaturePolicy(
          free: {Feature.fullSearch: PreviewFeatureRule(3)},
        ),
        owned: const {},
        uses: const {},
        at: at,
      );

      expect(
        () => FeatureAvailability.of(preview, Feature.fullSearch),
        throwsArgumentError,
      );
    });
  });
}
