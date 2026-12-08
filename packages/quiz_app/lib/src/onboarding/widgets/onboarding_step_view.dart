import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../onboarding_content.dart';

/// The text of one onboarding page.
///
/// The illustration isn't part of the page: `OnboardingView` draws one shared
/// scene on top, so it stays still while the pages slide. This view leaves
/// [illustrationSpace] empty at the top for it. The empty space still belongs
/// to the page, so swiping over the illustration changes the page.
class OnboardingStepView extends StatelessWidget {
  const OnboardingStepView({
    super.key,
    required this.step,
    required this.illustrationSpace,
  });

  final OnboardingStep step;
  final double illustrationSpace;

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
                    Text.rich(
                      TextSpan(
                        children: emphasizedSpans(
                          step.body,
                          step.emphasized,
                          emphasisStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.colors.onSurface,
                          ),
                        ),
                      ),
                      key: const ValueKey('onboarding-step-body'),
                      style: theme.typography.bodyLarge.copyWith(
                        color: theme.colors.onSurfaceMuted,
                      ),
                    ),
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

/// [text] split into spans, with each part in [emphasized] in
/// [emphasisStyle]. Parts that don't appear in [text] are ignored.
@visibleForTesting
List<TextSpan> emphasizedSpans(
  String text,
  List<String> emphasized, {
  required TextStyle emphasisStyle,
}) {
  assert(
    emphasized.every(text.contains),
    'Every emphasized part must appear in the text.',
  );
  final spans = <TextSpan>[];
  var start = 0;
  while (start < text.length) {
    String? match;
    var matchStart = text.length;
    for (final part in emphasized) {
      if (part.isEmpty) continue;
      final index = text.indexOf(part, start);
      if (index >= 0 && index < matchStart) {
        matchStart = index;
        match = part;
      }
    }
    if (match == null) {
      spans.add(TextSpan(text: text.substring(start)));
      break;
    }
    if (matchStart > start) {
      spans.add(TextSpan(text: text.substring(start, matchStart)));
    }
    spans.add(TextSpan(text: match, style: emphasisStyle));
    start = matchStart + match.length;
  }
  return spans;
}
