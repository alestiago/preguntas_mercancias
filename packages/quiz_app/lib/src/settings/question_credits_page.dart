import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;

import '../../l10n/app_localizations.dart';
import '../navigation/app_page.dart';

/// Cites where the questions of the app come from.
///
/// Settings link here only when `QuizAppConfiguration.questionCredits` is set.
class QuestionCreditsPage extends StatelessWidget implements AppPage {
  const QuestionCreditsPage({required this.credits, super.key});

  final String credits;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.questionCredits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.questionCredits)),
      body: SafeArea(
        child: AppContentFrame(
          child: ListView(
            padding: const EdgeInsets.all(AppLayout.pageHorizontalInset),
            children: [
              Text(
                credits,
                key: const ValueKey('question-credits-text'),
                style: UiKitTheme.of(context).typography.bodyLarge.copyWith(
                  color: UiKitTheme.of(context).colors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
