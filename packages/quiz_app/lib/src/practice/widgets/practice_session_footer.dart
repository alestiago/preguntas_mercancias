import 'package:flutter/material.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../bloc/practice_bloc.dart';

const _compact = AppButtonStyle(
  padding: EdgeInsets.symmetric(horizontal: AppSpacing.space12),
);

class PracticeSessionFooter extends StatelessWidget {
  /// Finds the primary button (next, finish or restart) in tests.
  static const nextKey = ValueKey('next-question-button');

  /// Finds the previous-question button in tests.
  static const previousKey = ValueKey('previous-question-button');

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
    final l10n = AppLocalizations.of(context);
    final previousButton = AppButton(
      key: PracticeSessionFooter.previousKey,
      kind: AppButtonKind.secondary,
      style: _compact,
      onPressed: isPreviousActionEnabled ? onPreviousQuestion : null,
      child: Text(l10n.previousQuestion),
    );
    final primaryButton = AppButton(
      key: PracticeSessionFooter.nextKey,
      style: _compact,
      onPressed: isPrimaryActionEnabled ? onPrimaryAction : null,
      trailing: Icon(switch (primaryAction) {
        PracticePrimaryAction.finish => Icons.check,
        PracticePrimaryAction.restart => Icons.refresh,
        PracticePrimaryAction.next => Icons.arrow_forward,
      }),
      child: Text(switch (primaryAction) {
        PracticePrimaryAction.finish => l10n.finishPractice,
        PracticePrimaryAction.restart => l10n.restartPractice,
        PracticePrimaryAction.next => l10n.nextQuestion,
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

        // "Anterior" takes what it needs and the main action the rest, so
        // both labels stay on one line.
        return Row(
          children: [
            previousButton,
            const SizedBox(width: AppSpacing.space12),
            Expanded(child: primaryButton),
          ],
        );
      },
    );
  }
}
