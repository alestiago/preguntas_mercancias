import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// What a screen needs to know about one limited action, such as starting the
/// official exam: whether it can, and if not, what to offer.
///
/// BLoCs build it from a [FeatureAccess] with [FeatureAvailability.of];
/// views read it and never see the decision or the app's policy (ADR 0012).
sealed class FeatureAvailability extends Equatable {
  const FeatureAvailability();

  /// What [access] means for an action that uses [feature], or null when
  /// the action should be hidden: this app turned it off and nothing would
  /// unlock it.
  static FeatureAvailability? of(FeatureAccess access, Feature feature) =>
      switch (access.decide(feature)) {
        AllowedFeatureDecision(
          :final remaining,
          :final limit,
          :final grantedBy,
        ) =>
          FeatureAvailable(
            remaining: remaining,
            limit: limit,
            grantedBy: grantedBy,
          ),
        DeniedFeatureDecision(:final suggestedEntitlement?, :final limit) =>
          FeatureLocked(
            feature: feature,
            entitlement: suggestedEntitlement,
            spentLimit: limit,
          ),
        DeniedFeatureDecision() => null,
        // A preview limits how many items a list shows, not whether an action
        // can run.
        final PartialFeatureDecision decision => throw ArgumentError.value(
          decision,
          'access',
          'A partial decision is for lists, not actions.',
        ),
      };

  /// Whether the action shows as Premium's: locked until bought, counting
  /// free uses, or allowed by what the user bought. Views mark it with the
  /// Premium badge and button either way; only a locked one offers Premium.
  bool get isPremiumAction;
}

/// The action can run now. With [remaining] and [limit] when its uses are
/// counted, to show "Te quedan 2 de 3 gratis", and [grantedBy] when the
/// user can because they bought it.
final class FeatureAvailable extends FeatureAvailability {
  const FeatureAvailable({this.remaining, this.limit, this.grantedBy})
    : assert(
        (remaining == null) == (limit == null),
        'Counted uses have both remaining uses and a limit.',
      );

  final int? remaining;
  final int? limit;

  /// What the user bought that allows it, where free wouldn't. Its main
  /// button keeps Premium's look and runs at once.
  final Entitlement? grantedBy;

  @override
  bool get isPremiumAction => limit != null || grantedBy != null;

  @override
  List<Object?> get props => [remaining, limit, grantedBy];
}

/// The action can't run until the user owns [entitlement]. Trying it opens
/// `PremiumSheet` for [feature].
final class FeatureLocked extends FeatureAvailability {
  const FeatureLocked({
    required this.feature,
    required this.entitlement,
    this.spentLimit,
  });

  final Feature feature;
  final Entitlement entitlement;

  /// The free uses the user spent, when that is why it is locked, to show
  /// "Has hecho tus 3 gratis". Null when it was never free.
  final int? spentLimit;

  @override
  bool get isPremiumAction => true;

  @override
  List<Object?> get props => [feature, entitlement, spentLimit];
}
