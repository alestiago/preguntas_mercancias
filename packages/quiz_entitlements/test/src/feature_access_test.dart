import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:test/test.dart';

void main() {
  group(FeatureAccess, () {
    final start = DateTime(2026, 12, 5, 9);

    FeatureAccess build(
      Map<Feature, FeatureRule> free, {
      Set<Entitlement> owned = const {},
      Map<Feature, List<DateTime>> uses = const {},
      DateTime? at,
    }) => FeatureAccess(
      policy: FeaturePolicy(
        free: free,
        grants: const {
          Entitlement.premium: {
            Feature.officialExam: UnlimitedFeatureRule(),
            Feature.simulacro: UnlimitedFeatureRule(),
            Feature.customPreset: UnlimitedFeatureRule(),
            Feature.fullSearch: UnlimitedFeatureRule(),
          },
        },
      ),
      owned: owned,
      uses: uses,
      at: at ?? start,
    );

    const premiumUnlock = [
      FeatureUnlock(
        entitlement: Entitlement.premium,
        rule: UnlimitedFeatureRule(),
      ),
    ];

    test('allows an unlimited feature and offers nothing', () {
      expect(
        build({}).decide(Feature.simulacro),
        const AllowedFeatureDecision(),
      );
    });

    test('unrestricted allows everything', () {
      final access = FeatureAccess.unrestricted(start);

      expect(
        Feature.values.map(access.decide),
        everyElement(const AllowedFeatureDecision()),
      );
    });

    test('denies a locked feature and says what unlocks it', () {
      final decision = build({Feature.customPreset: const LockedFeatureRule()})
          .decide(Feature.customPreset);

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

    test('denies with nothing to offer when no entitlement helps', () {
      final access = FeatureAccess(
        policy: const FeaturePolicy(
          free: {Feature.customPreset: LockedFeatureRule()},
        ),
        owned: const {},
        uses: const {},
        at: start,
      );

      final decision = access.decide(Feature.customPreset);

      expect(decision.suggestedEntitlement, isNull);
      expect((decision as DeniedFeatureDecision).canUnlock, isFalse);
    });

    test('shows part of a previewed feature and what unlocks it', () {
      expect(
        build({Feature.fullSearch: const PreviewFeatureRule(3)})
            .decide(Feature.fullSearch),
        const PartialFeatureDecision(3, unlocks: premiumUnlock),
      );
    });

    test('gives an owner the granted rule and offers nothing', () {
      expect(
        build(
          {Feature.customPreset: const LockedFeatureRule()},
          owned: {Entitlement.premium},
        ).decide(Feature.customPreset),
        const AllowedFeatureDecision(grantedBy: Entitlement.premium),
      );
    });

    group('with a usage limit', () {
      test('counts down the uses, then denies', () {
        var access = build({
          Feature.officialExam: const UsageLimitFeatureRule(3),
        });

        final decisions = <FeatureDecision>[];
        for (var i = 0; i < 4; i++) {
          final (:decision, :after) = access.use(Feature.officialExam);
          decisions.add(decision);
          access = after ?? access;
        }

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
            limit: 3,
            unlocks: premiumUnlock,
          ),
        ]);
      });

      test('counts only the uses inside the window', () {
        const rules = {
          Feature.simulacro: UsageLimitFeatureRule(
            1,
            window: Duration(days: 1),
          ),
        };
        final uses = {
          Feature.simulacro: [start],
        };

        expect(
          build(
            rules,
            uses: uses,
            at: start.add(const Duration(hours: 23)),
          ).decide(Feature.simulacro),
          isA<DeniedFeatureDecision>(),
        );
        expect(
          build(
            rules,
            uses: uses,
            at: start.add(const Duration(days: 1)),
          ).decide(Feature.simulacro),
          isA<AllowedFeatureDecision>(),
        );
      });

      test('keeps the uses of each feature apart', () {
        final access = build(
          {
            Feature.simulacro: const UsageLimitFeatureRule(1),
            Feature.customPreset: const UsageLimitFeatureRule(1),
          },
          uses: {
            Feature.simulacro: [start],
          },
        );

        expect(
          access.decide(Feature.customPreset),
          isA<AllowedFeatureDecision>(),
        );
      });
    });

    group('with a trial period', () {
      const week = Duration(days: 7);
      const rules = {Feature.customPreset: TrialPeriodFeatureRule(week)};

      test('allows it before the first use', () {
        expect(
          build(
            rules,
            at: start.add(const Duration(days: 30)),
          ).decide(Feature.customPreset),
          const AllowedFeatureDecision(unlocks: premiumUnlock),
        );
      });

      test('allows it until the period after the first use ends', () {
        final uses = {
          Feature.customPreset: [start.add(const Duration(days: 3)), start],
        };

        expect(
          build(
            rules,
            uses: uses,
            at: start.add(week - const Duration(minutes: 1)),
          ).decide(Feature.customPreset),
          isA<AllowedFeatureDecision>(),
        );
        expect(
          build(
            rules,
            uses: uses,
            at: start.add(week),
          ).decide(Feature.customPreset),
          const DeniedFeatureDecision(
            FeatureDenialReason.trialEnded,
            unlocks: premiumUnlock,
          ),
        );
      });
    });

    group('use', () {
      test('adds a use at its moment and keeps the rest', () {
        final earlier = start.subtract(const Duration(days: 1));
        final access = build(
          {Feature.officialExam: const UsageLimitFeatureRule(3)},
          uses: {
            Feature.customPreset: [earlier],
          },
        );

        final (:decision, :after) = access.use(Feature.officialExam);

        expect(decision, isA<AllowedFeatureDecision>());
        expect(after?.uses, {
          Feature.customPreset: [earlier],
          Feature.officialExam: [start],
        });
        expect(access.uses, {
          Feature.customPreset: [earlier],
        });
      });

      test('starts a trial with the first use', () {
        final access = build({
          Feature.customPreset: const TrialPeriodFeatureRule(Duration(days: 7)),
        });

        expect(access.use(Feature.customPreset).after?.uses, {
          Feature.customPreset: [start],
        });
      });

      test('records nothing for a feature that counts no uses', () {
        final unlimited = build({});
        final owner = build(
          {Feature.officialExam: const UsageLimitFeatureRule(3)},
          owned: {Entitlement.premium},
        );

        expect(unlimited.use(Feature.officialExam).after, isNull);
        expect(owner.use(Feature.officialExam), (
          decision: const AllowedFeatureDecision(
            grantedBy: Entitlement.premium,
          ),
          after: null,
        ));
      });

      test('records nothing when the use is denied', () {
        final access = build(
          {Feature.officialExam: const UsageLimitFeatureRule(1)},
          uses: {
            Feature.officialExam: [start],
          },
        );

        final (:decision, :after) = access.use(Feature.officialExam);

        expect(decision, isA<DeniedFeatureDecision>());
        expect(after, isNull);
      });
    });

    group('usageOf', () {
      test('counts every use of a limit for life, and never renews', () {
        final access = build(
          {Feature.officialExam: const UsageLimitFeatureRule(3)},
          uses: {
            Feature.officialExam: [
              start.subtract(const Duration(days: 400)),
              start.subtract(const Duration(days: 1)),
            ],
          },
        );

        expect(
          access.usageOf(Feature.officialExam),
          const FeatureUsage(rule: UsageLimitFeatureRule(3), used: 2),
        );
      });

      test('counts the uses in the window, and renews with the oldest', () {
        const rule = UsageLimitFeatureRule(2, window: Duration(days: 7));
        final oldest = start.subtract(const Duration(days: 5));
        final access = build(
          {Feature.simulacro: rule},
          uses: {
            Feature.simulacro: [
              start.subtract(const Duration(days: 1)),
              start.subtract(const Duration(days: 8)),
              oldest,
            ],
          },
        );

        expect(
          access.usageOf(Feature.simulacro),
          FeatureUsage(
            rule: rule,
            used: 2,
            renewsAt: oldest.add(const Duration(days: 7)),
          ),
        );
        // decide counts the same uses.
        expect(access.decide(Feature.simulacro), isA<DeniedFeatureDecision>());
      });

      test('renews nothing while no use counts', () {
        const rule = UsageLimitFeatureRule(1, window: Duration(days: 1));

        expect(
          build({Feature.simulacro: rule}).usageOf(Feature.simulacro),
          const FeatureUsage(rule: rule, used: 0),
        );
      });

      test('ends a trial its duration after the first use', () {
        const rule = TrialPeriodFeatureRule(Duration(days: 7));
        final first = start.subtract(const Duration(days: 2));
        final access = build(
          {Feature.customPreset: rule},
          uses: {
            Feature.customPreset: [start, first],
          },
        );

        expect(
          access.usageOf(Feature.customPreset),
          FeatureUsage(
            rule: rule,
            used: 2,
            endsAt: first.add(const Duration(days: 7)),
          ),
        );
        expect(
          build({Feature.customPreset: rule}).usageOf(Feature.customPreset),
          const FeatureUsage(rule: rule, used: 0),
        );
      });

      test('reports the rule of what the user owns', () {
        final access = build(
          {Feature.officialExam: const UsageLimitFeatureRule(3)},
          owned: {Entitlement.premium},
          uses: {
            Feature.officialExam: [start],
          },
        );

        expect(
          access.usageOf(Feature.officialExam),
          const FeatureUsage(rule: UnlimitedFeatureRule(), used: 1),
        );
      });

      test('reports a locked and a preview rule with their saved uses', () {
        final access = build({
          Feature.customPreset: const LockedFeatureRule(),
          Feature.fullSearch: const PreviewFeatureRule(3),
        });

        expect(
          access.usageOf(Feature.customPreset),
          const FeatureUsage(rule: LockedFeatureRule(), used: 0),
        );
        expect(
          access.usageOf(Feature.fullSearch),
          const FeatureUsage(rule: PreviewFeatureRule(3), used: 0),
        );
      });
    });
  });
}
