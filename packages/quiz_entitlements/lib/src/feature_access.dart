import 'package:equatable/equatable.dart';

import 'entitlement.dart';
import 'feature.dart';
import 'feature_decision.dart';
import 'feature_policy.dart';
import 'feature_rule.dart';
import 'feature_usage.dart';

/// What the user may use at one moment: one app's [policy], what the user
/// [owned], and when they used each feature.
///
/// Features never ask whether the user is Premium. Their BLoC asks [decide],
/// so what is limited, and how, stays in each app's [FeaturePolicy]. A value:
/// the repository that keeps the purchases and the uses builds a new one when
/// either changes, and records a use when one is allowed.
final class FeatureAccess extends Equatable {
  FeatureAccess({
    required this.policy,
    required Set<Entitlement> owned,
    required Map<Feature, List<DateTime>> uses,
    required this.at,
  }) : owned = Set.unmodifiable(owned),
       uses = Map.unmodifiable({
         for (final MapEntry(:key, :value) in uses.entries)
           key: List<DateTime>.unmodifiable(value),
       });

  /// Everything unlimited and nothing used, for an app that sells nothing.
  factory FeatureAccess.unrestricted(DateTime at) => FeatureAccess(
    policy: FeaturePolicy.unrestricted,
    owned: const {},
    uses: const {},
    at: at,
  );

  final FeaturePolicy policy;

  /// The entitlements the app treats the user as owning.
  final Set<Entitlement> owned;

  /// When the user used each feature, in any order. A feature never used is
  /// missing.
  final Map<Feature, List<DateTime>> uses;

  /// The moment [decide] answers for: a use counts in a window that contains
  /// it. A watched value can grow stale for rules with a window; deciding a
  /// use always reads the time again.
  final DateTime at;

  /// Whether the user may use [feature] now, and what would give them more.
  FeatureDecision decide(Feature feature) {
    final rule = policy.ruleFor(feature, owned);
    final unlocks = policy.unlocksFor(feature, owned);
    final grantedBy = policy.grantedBy(feature, owned);
    return switch (rule) {
      UnlimitedFeatureRule() => AllowedFeatureDecision(grantedBy: grantedBy),
      LockedFeatureRule() => DeniedFeatureDecision(
        FeatureDenialReason.locked,
        unlocks: unlocks,
      ),
      PreviewFeatureRule(:final visibleCount) => PartialFeatureDecision(
        visibleCount,
        unlocks: unlocks,
      ),
      UsageLimitFeatureRule(:final maxUses, :final window) => _decideUsage(
        feature,
        maxUses,
        window,
        unlocks,
        grantedBy,
      ),
      TrialPeriodFeatureRule(:final duration) => _decideTrial(
        feature,
        duration,
        unlocks,
        grantedBy,
      ),
    };
  }

  /// Decides [feature] as [decide] does and, when the use is allowed and its
  /// rule counts uses (a usage limit or a trial), gives the access after one
  /// more use at [at] as [after], for the repository to save. Otherwise
  /// [after] is null: nothing is recorded, so an unlimited feature keeps no
  /// history.
  ({FeatureDecision decision, FeatureAccess? after}) use(Feature feature) {
    final decision = decide(feature);
    final countsUses = switch (policy.ruleFor(feature, owned)) {
      UsageLimitFeatureRule() || TrialPeriodFeatureRule() => true,
      UnlimitedFeatureRule() ||
      LockedFeatureRule() ||
      PreviewFeatureRule() => false,
    };
    if (decision is! AllowedFeatureDecision || !countsUses) {
      return (decision: decision, after: null);
    }
    return (
      decision: decision,
      after: FeatureAccess(
        policy: policy,
        owned: owned,
        uses: {
          ...uses,
          feature: [...?uses[feature], at],
        },
        at: at,
      ),
    );
  }

  FeatureDecision _decideUsage(
    Feature feature,
    int maxUses,
    Duration? window,
    List<FeatureUnlock> unlocks,
    Entitlement? grantedBy,
  ) {
    final remaining = maxUses - _countedUses(feature, window).length;
    if (remaining <= 0) {
      return DeniedFeatureDecision(
        FeatureDenialReason.usageLimitReached,
        limit: maxUses,
        unlocks: unlocks,
      );
    }
    return AllowedFeatureDecision(
      remaining: remaining,
      limit: maxUses,
      grantedBy: grantedBy,
      unlocks: unlocks,
    );
  }

  FeatureDecision _decideTrial(
    Feature feature,
    Duration duration,
    List<FeatureUnlock> unlocks,
    Entitlement? grantedBy,
  ) {
    final firstUse = _firstUse(feature);
    if (firstUse == null || at.isBefore(firstUse.add(duration))) {
      return AllowedFeatureDecision(grantedBy: grantedBy, unlocks: unlocks);
    }
    return DeniedFeatureDecision(
      FeatureDenialReason.trialEnded,
      unlocks: unlocks,
    );
  }

  /// How much of [feature] the user has used under the rule that applies to
  /// them now, and when that changes, to show the limits. Counts as [decide]
  /// does.
  FeatureUsage usageOf(Feature feature) {
    final rule = policy.ruleFor(feature, owned);
    switch (rule) {
      case UsageLimitFeatureRule(:final window):
        final counted = _countedUses(feature, window);
        return FeatureUsage(
          rule: rule,
          used: counted.length,
          renewsAt: window == null ? null : counted.firstOrNull?.add(window),
        );
      case TrialPeriodFeatureRule(:final duration):
        return FeatureUsage(
          rule: rule,
          used: uses[feature]?.length ?? 0,
          endsAt: _firstUse(feature)?.add(duration),
        );
      case UnlimitedFeatureRule() ||
          LockedFeatureRule() ||
          PreviewFeatureRule():
        return FeatureUsage(rule: rule, used: uses[feature]?.length ?? 0);
    }
  }

  /// The uses of [feature] inside [window] before [at], or all of them when
  /// it is null, oldest first.
  List<DateTime> _countedUses(Feature feature, Duration? window) => [
    for (final used in uses[feature] ?? const <DateTime>[])
      if (window == null || at.difference(used) < window) used,
  ]..sort();

  /// The first use of [feature], or null when it was never used.
  DateTime? _firstUse(Feature feature) {
    final featureUses = uses[feature];
    if (featureUses == null || featureUses.isEmpty) return null;
    return featureUses.reduce((a, b) => a.isBefore(b) ? a : b);
  }

  @override
  List<Object?> get props => [policy, owned, uses, at];
}
