import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:test/test.dart';

void main() {
  group(FeaturePolicy, () {
    const policy = FeaturePolicy(
      free: {
        Feature.simulacro: UsageLimitFeatureRule(3),
        Feature.customPreset: LockedFeatureRule(),
        Feature.fullSearch: PreviewFeatureRule(3),
      },
      grants: {
        Entitlement.premium: {
          Feature.simulacro: UnlimitedFeatureRule(),
          Feature.fullSearch: LockedFeatureRule(),
        },
      },
    );

    test('lasts for ever unless it says how long', () {
      expect(policy.durations, isEmpty);
      expect(
        policy,
        isNot(
          FeaturePolicy(
            free: policy.free,
            grants: policy.grants,
            durations: const {Entitlement.premium: Duration(days: 365)},
          ),
        ),
      );
    });

    test('endsAtFor adds the duration to the day it is bought', () {
      final paid = DateTime.utc(2026, 12, 12);
      const annual = FeaturePolicy(
        durations: {Entitlement.premium: Duration(days: 365)},
      );
      expect(policy.endsAtFor(Entitlement.premium, paid), isNull);
      expect(
        annual.endsAtFor(Entitlement.premium, paid),
        DateTime.utc(2027, 12, 12),
      );
    });

    group('ruleFor', () {
      test('gives the free rule to a user who owns nothing', () {
        expect(
          policy.ruleFor(Feature.simulacro, {}),
          const UsageLimitFeatureRule(3),
        );
      });

      test('gives the granted rule to a user who owns the entitlement', () {
        expect(
          policy.ruleFor(Feature.simulacro, {Entitlement.premium}),
          const UnlimitedFeatureRule(),
        );
      });

      test('falls back to the free rule when nothing owned grants one', () {
        expect(
          policy.ruleFor(Feature.customPreset, {Entitlement.premium}),
          const LockedFeatureRule(),
        );
      });

      test('leaves a feature with no rule unlimited', () {
        expect(
          FeaturePolicy.unrestricted.ruleFor(Feature.simulacro, {}),
          const UnlimitedFeatureRule(),
        );
      });
    });

    group('grantedBy', () {
      test('is the owned entitlement whose rule applies', () {
        expect(
          policy.grantedBy(Feature.simulacro, {Entitlement.premium}),
          Entitlement.premium,
        );
      });

      test('is null for a user who owns nothing', () {
        expect(policy.grantedBy(Feature.simulacro, const {}), isNull);
      });

      test('is null when the grant is the free rule', () {
        const sameAsFree = FeaturePolicy(
          grants: {
            Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
          },
        );

        expect(
          sameAsFree.grantedBy(Feature.officialExam, {Entitlement.premium}),
          isNull,
        );
      });

      test('is null when no owned entitlement grants the feature', () {
        expect(
          policy.grantedBy(Feature.officialExam, {Entitlement.premium}),
          isNull,
        );
      });
    });

    group('improvedBy', () {
      test('lists what an entitlement gives more of than free', () {
        const policy = FeaturePolicy(
          free: {
            Feature.officialExam: UsageLimitFeatureRule(3),
            Feature.simulacro: UsageLimitFeatureRule(3),
          },
          grants: {
            Entitlement.premium: {
              // Locked, or the same as free: no benefit.
              Feature.officialExam: LockedFeatureRule(),
              Feature.simulacro: UsageLimitFeatureRule(3),
              Feature.customPreset: UnlimitedFeatureRule(),
              Feature.fullSearch: PreviewFeatureRule(10),
            },
          },
        );

        expect(policy.improvedBy(Entitlement.premium), [Feature.fullSearch]);
      });

      test('is empty when nothing is granted', () {
        expect(
          FeaturePolicy.unrestricted.improvedBy(Entitlement.premium),
          isEmpty,
        );
      });
    });

    group('unlocksFor', () {
      test('offers the entitlements the user lacks, with what they give', () {
        expect(policy.unlocksFor(Feature.simulacro, {}), const [
          FeatureUnlock(
            entitlement: Entitlement.premium,
            rule: UnlimitedFeatureRule(),
          ),
        ]);
      });

      test('offers nothing the user already owns', () {
        expect(
          policy.unlocksFor(Feature.simulacro, {Entitlement.premium}),
          isEmpty,
        );
      });

      test('offers nothing when no entitlement grants the feature', () {
        expect(policy.unlocksFor(Feature.customPreset, {}), isEmpty);
      });

      test('leaves out grants that keep the feature locked', () {
        expect(policy.unlocksFor(Feature.fullSearch, {}), isEmpty);
      });
    });
  });
}
