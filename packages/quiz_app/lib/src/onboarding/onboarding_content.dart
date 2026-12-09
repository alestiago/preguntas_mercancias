import 'package:flutter/widgets.dart';

/// What an app explains on its first launch.
///
/// Every claim must match how the app behaves.
///
/// After [steps], every app shows one more page, where the user chooses
/// whether to shuffle the answers. Its text is the same in every app; only its
/// illustration comes from here.
@immutable
final class OnboardingContent {
  const OnboardingContent({
    required this.steps,
    this.answerShuffleIllustration,
  });

  /// The pages that explain the app, in order.
  final List<OnboardingStep> steps;

  /// Shown above the answer-shuffle choice, the last page. Screen readers
  /// should skip it, like a step's illustration.
  final Widget? answerShuffleIllustration;

  /// Whether any page has an illustration. When none has, pages only have
  /// text.
  bool get hasIllustrations =>
      answerShuffleIllustration != null ||
      steps.any((step) => step.illustration != null);
}

/// One onboarding page: a title, a body and, optionally, an illustration.
@immutable
final class OnboardingStep {
  const OnboardingStep({
    required this.title,
    required this.body,
    this.illustration,
  });

  final String title;

  /// Markdown, such as `**Ministerio de Transportes**` for a part in bold.
  final String body;

  /// Shown above the text, scaled to fit. Screen readers should skip it: the
  /// title and body say everything.
  final Widget? illustration;
}
