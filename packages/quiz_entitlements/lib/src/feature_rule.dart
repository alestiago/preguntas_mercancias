import 'package:equatable/equatable.dart';

/// How much of a feature a user may use.
///
/// Each kind of limit is a variant, so the compiler points to every place that
/// must handle a new one.
sealed class FeatureRule extends Equatable {
  const FeatureRule();

  @override
  List<Object?> get props => [runtimeType];
}

/// No limit.
final class UnlimitedFeatureRule extends FeatureRule {
  const UnlimitedFeatureRule();
}

/// Not available.
final class LockedFeatureRule extends FeatureRule {
  const LockedFeatureRule();
}

/// At most [maxUses] uses, counted over the last [window], or ever when it is
/// null.
final class UsageLimitFeatureRule extends FeatureRule {
  const UsageLimitFeatureRule(this.maxUses, {this.window})
    : assert(maxUses > 0, 'Use LockedFeatureRule for no uses at all.');

  final int maxUses;
  final Duration? window;

  @override
  List<Object?> get props => [maxUses, window];
}

/// Available for [duration] from the first use, then closed.
final class TrialPeriodFeatureRule extends FeatureRule {
  const TrialPeriodFeatureRule(this.duration);

  final Duration duration;

  @override
  List<Object?> get props => [duration];
}

/// Only the first [visibleCount] items of a list, such as search results.
final class PreviewFeatureRule extends FeatureRule {
  const PreviewFeatureRule(this.visibleCount)
    : assert(visibleCount > 0, 'Use LockedFeatureRule to show nothing.');

  final int visibleCount;

  @override
  List<Object?> get props => [visibleCount];
}
