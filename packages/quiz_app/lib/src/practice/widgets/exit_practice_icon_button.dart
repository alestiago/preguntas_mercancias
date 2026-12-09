import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

class ExitPracticeIconButton extends StatelessWidget {
  /// Finds this button in tests.
  static const exitButtonKey = ValueKey('exit-practice-button');

  /// Finds the pause button of the exit dialog in tests.
  static const pauseButtonKey = ValueKey('exit-simulacro-pause-button');

  /// Finds the discard button of the exit dialog in tests.
  static const discardButtonKey = ValueKey('exit-simulacro-discard-button');

  const ExitPracticeIconButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return IconButton(
      key: ExitPracticeIconButton.exitButtonKey,
      tooltip: l10n.exitSimulacro,
      onPressed: onPressed,
      icon: const Icon(Icons.close),
    );
  }
}

/// What to do with a simulacro that the user leaves (ADR 0009).
enum ExamExitChoice {
  /// Save it, to continue it later.
  pause,

  /// Delete it. Its answers keep counting for progress.
  discard,
}

/// Asks whether to pause or discard the simulacro being left. Completes with
/// null when the user cancels.
Future<ExamExitChoice?> showExitExamDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);

  return showDialog<ExamExitChoice>(
    context: context,
    builder: (dialogContext) {
      final theme = UiKitTheme.of(dialogContext);
      return Dialog(
        // Large text may not fit: the content scrolls.
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space24,
              AppSpacing.space24,
              AppSpacing.space24,
              AppSpacing.space16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.exitSimulacroDialogTitle,
                    style: theme.typography.heading.copyWith(
                      color: theme.colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  l10n.exitSimulacroDialogMessage,
                  style: theme.typography.body.copyWith(
                    fontSize: 14.5,
                    height: 1.45,
                    color: theme.colors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.space24),
                AppButton(
                  key: ExitPracticeIconButton.pauseButtonKey,
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(ExamExitChoice.pause),
                  child: Text(l10n.exitSimulacroPause),
                ),
                const SizedBox(height: AppSpacing.space4),
                AppButton(
                  key: ExitPracticeIconButton.discardButtonKey,
                  kind: AppButtonKind.danger,
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(ExamExitChoice.discard),
                  child: Text(l10n.exitSimulacroDiscard),
                ),
                AppButton(
                  key: const ValueKey('exit-simulacro-cancel-button'),
                  kind: AppButtonKind.quiet,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
