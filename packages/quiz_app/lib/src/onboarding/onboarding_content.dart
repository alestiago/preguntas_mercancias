import 'package:flutter/widgets.dart';

/// Draws the illustration shared by every onboarding page.
///
/// [page] is fractional while the user swipes between pages.
typedef OnboardingIllustrationBuilder = Widget Function(
  BuildContext context,
  double page,
  int pageCount,
);

/// What an app explains on its first launch.
///
/// Every claim must match how the app behaves.
@immutable
final class OnboardingContent {
  const OnboardingContent({required this.steps, this.illustrationBuilder});

  /// The pages, in order.
  final List<OnboardingStep> steps;

  /// When null, pages only have text.
  final OnboardingIllustrationBuilder? illustrationBuilder;
}

/// One onboarding page: a title and a body.
@immutable
final class OnboardingStep {
  const OnboardingStep({required this.title, required this.body});

  final String title;
  final String body;
}
