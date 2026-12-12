import 'package:equatable/equatable.dart';

import 'feature_rule.dart';

/// How much of a feature the user has used under the [rule] that applies to
/// them now, and when that changes. Built by `FeatureAccess.usageOf`, to show
/// the limits rather than to decide a use.
final class FeatureUsage extends Equatable {
  const FeatureUsage({
    required this.rule,
    required this.used,
    this.renewsAt,
    this.endsAt,
  }) : assert(used >= 0, 'Uses are never negative.');

  /// The rule that applies to the user now, given what they own.
  final FeatureRule rule;

  /// The uses that count now: for a [UsageLimitFeatureRule] with a window,
  /// those inside it. Otherwise every saved use, which includes those made
  /// before the user got more of the feature.
  final int used;

  /// For a [UsageLimitFeatureRule] with a window, when the oldest use that
  /// counts stops counting and gives one back. Null when no use counts, or
  /// when the limit is for life.
  final DateTime? renewsAt;

  /// For a [TrialPeriodFeatureRule], when the trial ends. Null until the first
  /// use starts it.
  final DateTime? endsAt;

  @override
  List<Object?> get props => [rule, used, renewsAt, endsAt];
}
