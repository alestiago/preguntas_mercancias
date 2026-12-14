import 'package:equatable/equatable.dart';

import 'entitlement.dart';
import 'feature_policy.dart';

/// Whether a user may use a feature now, and what would give them more.
sealed class FeatureDecision extends Equatable {
  const FeatureDecision({this.unlocks = const []});

  /// The ways to get more of the feature, in the order to offer them. Empty
  /// when nothing would improve it, for example when the feature is already
  /// unlimited.
  final List<FeatureUnlock> unlocks;

  /// The entitlement to offer first, such as Premium on a paywall.
  Entitlement? get suggestedEntitlement =>
      unlocks.isEmpty ? null : unlocks.first.entitlement;

  @override
  List<Object?> get props => [unlocks];
}

/// The user may use the feature.
final class AllowedFeatureDecision extends FeatureDecision {
  const AllowedFeatureDecision({
    this.remaining,
    this.limit,
    this.grantedBy,
    super.unlocks,
  }) : assert(
         (remaining == null) == (limit == null),
         'A counted feature has both remaining uses and a limit.',
       );

  /// The uses left, counting this one, when the feature counts them. Shown as
  /// "Te quedan 2 de 3".
  final int? remaining;

  /// The uses allowed in total, when the feature counts them.
  final int? limit;

  /// The entitlement the user owns that allows it, where the free rule
  /// wouldn't (`FeaturePolicy.grantedBy`). Screens keep marking the feature
  /// as that entitlement's, and use it without offering it. Null when it is
  /// free.
  final Entitlement? grantedBy;

  @override
  List<Object?> get props => [remaining, limit, grantedBy, unlocks];
}

/// The user may see only the first [visibleCount] items.
final class PartialFeatureDecision extends FeatureDecision {
  const PartialFeatureDecision(this.visibleCount, {super.unlocks});

  final int visibleCount;

  @override
  List<Object?> get props => [visibleCount, unlocks];
}

/// The user may not use the feature now.
final class DeniedFeatureDecision extends FeatureDecision {
  const DeniedFeatureDecision(this.reason, {this.limit, super.unlocks});

  final FeatureDenialReason reason;

  /// The uses the rule allowed, all spent, when [reason] is
  /// [FeatureDenialReason.usageLimitReached]. Shown as "Has hecho tus 3".
  final int? limit;

  /// False when no entitlement would help, for example a feature an app turned
  /// off. Then hide the entry point instead of showing a paywall.
  bool get canUnlock => unlocks.isNotEmpty;

  @override
  List<Object?> get props => [reason, limit, unlocks];
}

/// Why a feature is denied.
enum FeatureDenialReason {
  /// The feature is not available without an entitlement.
  locked,

  /// The user has used all the uses the rule allows.
  usageLimitReached,

  /// The trial period that started with the first use is over.
  trialEnded,
}
