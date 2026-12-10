import 'package:flutter/material.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../onboarding_content.dart';

/// The text of one onboarding page.
///
/// The illustration isn't part of the page: `OnboardingView` draws one shared
/// scene on top, so it stays still while the pages slide. This view leaves
/// [illustrationSpace] empty at the top for it. The empty space still belongs
/// to the page, so swiping over the illustration changes the page.
class OnboardingStepView extends StatelessWidget {
  /// Finds the body text in tests.
  @visibleForTesting
  static const bodyKey = ValueKey('onboarding-step-body');

  const OnboardingStepView({
    super.key,
    required this.step,
    required this.illustrationSpace,
    this.child,
  });

  final OnboardingStep step;
  final double illustrationSpace;

  /// Shown below the body, such as the choices of a setting.
  final Widget? child;

  /// Keeps the title and body to a similar measure. A body that runs the full
  /// width of the screen looks unbalanced under a shorter title.
  static const textMaxWidth = 320.0;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);

    return Column(
      children: [
        SizedBox(height: illustrationSpace),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppLayout.pageHorizontalInset,
              vertical: 28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: textMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      key: const ValueKey('onboarding-step-title'),
                      style: theme.typography.title.copyWith(
                        color: theme.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    MarkdownBody(
                      key: OnboardingStepView.bodyKey,
                      data: step.body,
                      styleSheet: MarkdownStyleSheet(
                        p: theme.typography.bodyLarge.copyWith(
                          color: theme.colors.onSurfaceMuted,
                        ),
                        pPadding: EdgeInsets.zero,
                        // Merged onto `p`, so it only sets what changes.
                        strong: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: theme.colors.onSurface,
                        ),
                      ),
                    ),
                    if (child case final child?) ...[
                      const SizedBox(height: AppSpacing.space8),
                      child,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
