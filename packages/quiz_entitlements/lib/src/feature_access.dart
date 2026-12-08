import 'feature.dart';
import 'feature_decision.dart';
import 'feature_policy.dart';
import 'feature_rule.dart';
import 'repositories.dart';

/// Decides whether the user may use a feature.
///
/// Features ask it instead of asking whether the user is Premium, so what is
/// limited, and how, stays in each app's [FeaturePolicy].
final class FeatureAccess {
  FeatureAccess({
    required this.policy,
    required EntitlementRepository entitlements,
    required FeatureUsageRepository usage,
    DateTime Function()? now,
  }) : _entitlements = entitlements,
       _usage = usage,
       _now = now ?? DateTime.now;

  final FeaturePolicy policy;
  final EntitlementRepository _entitlements;
  final FeatureUsageRepository _usage;
  final DateTime Function() _now;

  /// The decision for [feature] now, without spending a use. For counters,
  /// badges and partial lists.
  Future<FeatureDecision> check(Feature feature) async {
    final owned = await _entitlements.current();
    final rule = policy.ruleFor(feature, owned);
    final unlocks = policy.unlocksFor(feature, owned);
    return switch (rule) {
      UnlimitedFeatureRule() => const AllowedFeatureDecision(),
      LockedFeatureRule() => DeniedFeatureDecision(
        FeatureDenialReason.locked,
        unlocks: unlocks,
      ),
      PreviewFeatureRule(:final visibleCount) => PartialFeatureDecision(
        visibleCount,
        unlocks: unlocks,
      ),
      UsageLimitFeatureRule(:final maxUses, :final window) => _checkUsage(
        feature,
        maxUses,
        window,
        unlocks,
      ),
      TrialPeriodFeatureRule(:final duration) => _checkTrial(
        feature,
        duration,
        unlocks,
      ),
    };
  }

  /// Like [check], and saves one use when the decision is
  /// [AllowedFeatureDecision]. Call it where the use happens, such as when a
  /// simulacro starts. The decision returned is the one from before the use.
  Future<FeatureDecision> use(Feature feature) async {
    final decision = await check(feature);
    if (decision is AllowedFeatureDecision) {
      await _usage.record(feature, _now());
    }
    return decision;
  }

  Future<FeatureDecision> _checkUsage(
    Feature feature,
    int maxUses,
    Duration? window,
    List<FeatureUnlock> unlocks,
  ) async {
    final now = _now();
    final uses = await _usage.usesOf(feature);
    final counted = window == null
        ? uses.length
        : uses.where((at) => now.difference(at) < window).length;
    final remaining = maxUses - counted;
    if (remaining <= 0) {
      return DeniedFeatureDecision(
        FeatureDenialReason.usageLimitReached,
        unlocks: unlocks,
      );
    }
    return AllowedFeatureDecision(
      remaining: remaining,
      limit: maxUses,
      unlocks: unlocks,
    );
  }

  Future<FeatureDecision> _checkTrial(
    Feature feature,
    Duration duration,
    List<FeatureUnlock> unlocks,
  ) async {
    final uses = await _usage.usesOf(feature);
    if (uses.isEmpty) return AllowedFeatureDecision(unlocks: unlocks);
    final firstUse = uses.reduce((a, b) => a.isBefore(b) ? a : b);
    if (_now().isBefore(firstUse.add(duration))) {
      return AllowedFeatureDecision(unlocks: unlocks);
    }
    return DeniedFeatureDecision(
      FeatureDenialReason.trialEnded,
      unlocks: unlocks,
    );
  }
}
