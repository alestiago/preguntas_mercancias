import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// What a screen needs to know about one limited action, such as starting the
/// official exam: whether it can, and if not, what to offer.
///
/// BLoCs build it from a [FeatureDecision] with [FeatureAvailability.of];
/// views read it and never see the decision or the app's policy (ADR 0012).
sealed class FeatureAvailability extends Equatable {
  const FeatureAvailability();

  /// The availability that [decision] means for an action, or null when the
  /// action should be hidden: this app turned it off and nothing would unlock
  /// it.
  static FeatureAvailability? of(FeatureDecision decision) =>
      switch (decision) {
        AllowedFeatureDecision(:final remaining, :final limit) =>
          FeatureAvailable(remaining: remaining, limit: limit),
        DeniedFeatureDecision(:final suggestedEntitlement?) => FeatureLocked(
          offer: suggestedEntitlement,
        ),
        DeniedFeatureDecision() => null,
        // A preview limits how many items a list shows, not whether an action
        // can run.
        PartialFeatureDecision() => throw ArgumentError.value(
          decision,
          'decision',
          'A partial decision is for lists, not actions.',
        ),
      };
}

/// The action can run now. With [remaining] and [limit] when its uses are
/// counted, to show "Te quedan 2 de 3 gratis".
final class FeatureAvailable extends FeatureAvailability {
  const FeatureAvailable({this.remaining, this.limit})
    : assert(
        (remaining == null) == (limit == null),
        'Counted uses have both remaining uses and a limit.',
      );

  final int? remaining;
  final int? limit;

  @override
  List<Object?> get props => [remaining, limit];
}

/// The action can't run until the user owns [offer].
final class FeatureLocked extends FeatureAvailability {
  const FeatureLocked({required this.offer});

  final Entitlement offer;

  @override
  List<Object?> get props => [offer];
}
