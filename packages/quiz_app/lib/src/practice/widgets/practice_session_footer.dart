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
    this.banner,
  });

  final PracticePrimaryAction primaryAction;
  final bool isPrimaryActionEnabled;
  final bool isPreviousActionEnabled;
  final VoidCallback onPrimaryAction;
  final VoidCallback onPreviousQuestion;

  /// Shown above the actions, such as the verdict of the answered question.
  /// It grows in and out when it appears or goes away.
  final Widget? banner;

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

    final banner = this.banner;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: banner == null
                ? const SizedBox(
                    key: ValueKey('no-banner'),
                    width: double.infinity,
                  )
                : Padding(
                    key: ValueKey(banner.key),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: banner,
                  ),
          ),
        ),
        _PracticeSessionActions(
          previousButton: previousButton,
          primaryButton: primaryButton,
        ),
      ],
    );
  }
}

class _PracticeSessionActions extends StatelessWidget {
  const _PracticeSessionActions({
    required this.previousButton,
    required this.primaryButton,
  });

  final Widget previousButton;
  final Widget primaryButton;

  @override
  Widget build(BuildContext context) {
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
