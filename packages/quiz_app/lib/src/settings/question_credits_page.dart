import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Cites where the questions of the app come from.
///
/// Settings link here only when `QuizAppConfiguration.questionCredits` is set.
class QuestionCreditsPage extends StatelessWidget {
  const QuestionCreditsPage({required this.credits, super.key});

  final String credits;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.questionCredits)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              credits,
              key: const ValueKey('question-credits-text'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
