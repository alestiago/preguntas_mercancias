import 'package:flutter/material.dart';
import 'package:flutter_kit/flutter_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../bloc/practice_bloc.dart';

class PracticeSessionFooter extends StatelessWidget {
  const PracticeSessionFooter({
    super.key,
    required this.primaryAction,
    required this.isPrimaryActionEnabled,
    required this.isPreviousActionEnabled,
    required this.onPrimaryAction,
    required this.onPreviousQuestion,
  });

  final PracticePrimaryAction primaryAction;
  final bool isPrimaryActionEnabled;
  final bool isPreviousActionEnabled;
  final VoidCallback onPrimaryAction;
  final VoidCallback onPreviousQuestion;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final previousButton = OutlinedButton.icon(
      key: const ValueKey('previous-question-button'),
      onPressed: isPreviousActionEnabled ? onPreviousQuestion : null,
      icon: const Icon(Icons.arrow_back),
      label: Text(localizations.previousQuestion),
    );
    final primaryButton = FilledButton.icon(
      key: const ValueKey('next-question-button'),
      onPressed: isPrimaryActionEnabled ? onPrimaryAction : null,
      icon: Icon(switch (primaryAction) {
        PracticePrimaryAction.finish => Icons.check,
        PracticePrimaryAction.restart => Icons.refresh,
        PracticePrimaryAction.next => Icons.arrow_forward,
      }),
      label: Text(switch (primaryAction) {
        PracticePrimaryAction.finish => localizations.finishPractice,
        PracticePrimaryAction.restart => localizations.restartPractice,
        PracticePrimaryAction.next => localizations.nextQuestion,
      }),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackActions =
            constraints.maxWidth < 360 || context.prefersLargeText;
        if (stackActions) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              previousButton,
              const SizedBox(height: 8),
              primaryButton,
            ],
          );
        }

        // Without a Spacer, so each button can take half the width and its
        // label stays on one line.
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(fit: FlexFit.loose, child: previousButton),
            const SizedBox(width: 8),
            Flexible(fit: FlexFit.loose, child: primaryButton),
          ],
        );
      },
    );
  }
}
