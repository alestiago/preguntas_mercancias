import 'package:flutter/widgets.dart';

/// What an app explains on its first launch.
///
/// Every claim must match how the app behaves.
@immutable
final class OnboardingContent {
  const OnboardingContent({required this.steps});

  /// The pages, in order.
  final List<OnboardingStep> steps;

  /// Whether any page has an illustration. When none has, pages only have
  /// text.
  bool get hasIllustrations => steps.any((step) => step.illustration != null);
}

/// One onboarding page: a title, a body and, optionally, an illustration.
@immutable
final class OnboardingStep {
  const OnboardingStep({
    required this.title,
    required this.body,
    this.emphasized = const [],
    this.illustration,
  });

  final String title;
  final String body;

  /// Parts of [body] shown in bold, such as who publishes the questions. Each
  /// must appear in [body].
  final List<String> emphasized;

  /// Shown above the text, scaled to fit. Screen readers should skip it: the
  /// title and body say everything.
  final Widget? illustration;
}
