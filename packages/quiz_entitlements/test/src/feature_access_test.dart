import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:test/test.dart';

void main() {
  group(FeatureAccess, () {
    final start = DateTime(2026, 12, 5, 9);
    late DateTime now;
    late _FakeEntitlements entitlements;
    late _FakeUsage usage;

    setUp(() {
      now = start;
      entitlements = _FakeEntitlements();
      usage = _FakeUsage();
    });

    FeatureAccess build(Map<Feature, FeatureRule> free) => FeatureAccess(
      policy: FeaturePolicy(
        free: free,
        grants: const {
          Entitlement.premium: {
            Feature.simulacro: UnlimitedFeatureRule(),
            Feature.customPreset: UnlimitedFeatureRule(),
            Feature.fullSearch: UnlimitedFeatureRule(),
          },
        },
      ),
      entitlements: entitlements,
      usage: usage,
      now: () => now,
    );

    const premiumUnlock = [
      FeatureUnlock(
        entitlement: Entitlement.premium,
        rule: UnlimitedFeatureRule(),
      ),
    ];

    test('allows an unlimited feature and offers nothing', () async {
      final access = build({});

      expect(
        await access.check(Feature.simulacro),
        const AllowedFeatureDecision(),
      );
    });

    test('denies a locked feature and says what unlocks it', () async {
      final access = build({Feature.customPreset: const LockedFeatureRule()});

      final decision = await access.check(Feature.customPreset);

      expect(
        decision,
        const DeniedFeatureDecision(
          FeatureDenialReason.locked,
          unlocks: premiumUnlock,
        ),
      );
      expect(decision.suggestedEntitlement, Entitlement.premium);
      expect((decision as DeniedFeatureDecision).canUnlock, isTrue);
    });

    test('denies with nothing to offer when no entitlement helps', () async {
      final access = FeatureAccess(
        policy: const FeaturePolicy(
          free: {Feature.customPreset: LockedFeatureRule()},
        ),
        entitlements: entitlements,
        usage: usage,
      );

      final decision = await access.check(Feature.customPreset);

      expect(decision.suggestedEntitlement, isNull);
      expect((decision as DeniedFeatureDecision).canUnlock, isFalse);
    });

    test('shows part of a previewed feature and what unlocks it', () async {
      final access = build({Feature.fullSearch: const PreviewFeatureRule(3)});

      expect(
        await access.check(Feature.fullSearch),
        const PartialFeatureDecision(3, unlocks: premiumUnlock),
      );
    });

    test('gives an owner the granted rule and offers nothing', () async {
      entitlements.owned = {Entitlement.premium};
      final access = build({Feature.customPreset: const LockedFeatureRule()});

      expect(
        await access.check(Feature.customPreset),
        const AllowedFeatureDecision(),
      );
    });

    group('with a usage limit', () {
      test('counts down the uses, then denies', () async {
        final access = build({
          Feature.simulacro: const UsageLimitFeatureRule(3),
        });

        final decisions = [
          for (var i = 0; i < 4; i++) await access.use(Feature.simulacro),
        ];

        expect(decisions, const [
          AllowedFeatureDecision(
            remaining: 3,
            limit: 3,
            unlocks: premiumUnlock,
          ),
          AllowedFeatureDecision(
            remaining: 2,
            limit: 3,
            unlocks: premiumUnlock,
          ),
          AllowedFeatureDecision(
            remaining: 1,
            limit: 3,
            unlocks: premiumUnlock,
          ),
          DeniedFeatureDecision(
            FeatureDenialReason.usageLimitReached,
            unlocks: premiumUnlock,
          ),
        ]);
        expect(usage.uses[Feature.simulacro], hasLength(3));
      });

      test('check spends no use', () async {
        final access = build({
          Feature.simulacro: const UsageLimitFeatureRule(1),
        });

        await access.check(Feature.simulacro);
        await access.check(Feature.simulacro);

        expect(usage.uses[Feature.simulacro], isNull);
      });

      test('counts only the uses inside the window', () async {
        final access = build({
          Feature.simulacro: const UsageLimitFeatureRule(
            1,
            window: Duration(days: 1),
          ),
        });
        await access.use(Feature.simulacro);

        now = start.add(const Duration(hours: 23));
        expect(
          await access.check(Feature.simulacro),
          isA<DeniedFeatureDecision>(),
        );

        now = start.add(const Duration(days: 1));
        expect(
          await access.check(Feature.simulacro),
          isA<AllowedFeatureDecision>(),
        );
      });

      test('keeps the uses of each feature apart', () async {
        final access = build({
          Feature.simulacro: const UsageLimitFeatureRule(1),
          Feature.customPreset: const UsageLimitFeatureRule(1),
        });
        await access.use(Feature.simulacro);

        expect(
          await access.check(Feature.customPreset),
          isA<AllowedFeatureDecision>(),
        );
      });
    });

    group('with a trial period', () {
      const week = Duration(days: 7);

      test('allows it before the first use without starting it', () async {
        final access = build({
          Feature.customPreset: const TrialPeriodFeatureRule(week),
        });

        await access.check(Feature.customPreset);
        now = start.add(const Duration(days: 30));

        expect(
          await access.check(Feature.customPreset),
          const AllowedFeatureDecision(unlocks: premiumUnlock),
        );
      });

      test('allows it until the period after the first use ends', () async {
        final access = build({
          Feature.customPreset: const TrialPeriodFeatureRule(week),
        });
        await access.use(Feature.customPreset);

        now = start.add(const Duration(days: 3));
        await access.use(Feature.customPreset);
        now = start.add(week - const Duration(minutes: 1));
        expect(
          await access.check(Feature.customPreset),
          isA<AllowedFeatureDecision>(),
        );

        now = start.add(week);
        expect(
          await access.check(Feature.customPreset),
          const DeniedFeatureDecision(
            FeatureDenialReason.trialEnded,
            unlocks: premiumUnlock,
          ),
        );
      });
    });

    test('a denied use is not saved', () async {
      final access = build({Feature.customPreset: const LockedFeatureRule()});

      await access.use(Feature.customPreset);

      expect(usage.uses[Feature.customPreset], isNull);
    });
  });
}

final class _FakeEntitlements implements EntitlementRepository {
  Set<Entitlement> owned = {};

  @override
  Future<Set<Entitlement>> current() async => owned;
}

final class _FakeUsage implements FeatureUsageRepository {
  final Map<Feature, List<DateTime>> uses = {};

  @override
  Future<List<DateTime>> usesOf(Feature feature) async => [...?uses[feature]];

  @override
  Future<void> record(Feature feature, DateTime at) async {
    (uses[feature] ??= []).add(at);
  }
}
