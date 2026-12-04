import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

/// Dots showing which onboarding page is visible.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.pageCount,
    required this.currentIndex,
  });

  final int pageCount;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppStepIndicator(
      count: pageCount,
      current: currentIndex,
      semanticLabel: l10n.onboardingPageIndicatorSemantics(
        currentIndex + 1,
        pageCount,
      ),
    );
  }
}
