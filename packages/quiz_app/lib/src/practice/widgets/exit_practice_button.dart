import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

class ExitPracticeIconButton extends StatelessWidget {
  const ExitPracticeIconButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return IconButton(
      key: const ValueKey('exit-practice-button'),
      tooltip: localizations.exitSimulacro,
      onPressed: onPressed,
      icon: const Icon(Icons.close),
    );
  }
}

/// What to do with a simulacro that the user leaves (ADR 0009).
enum SimulacroExitChoice {
  /// Save it, to continue it later.
  pause,

  /// Delete it. Its answers keep counting for progress.
  discard,
}

/// Asks whether to pause or discard the simulacro being left. Completes with
/// null when the user cancels.
Future<SimulacroExitChoice?> showExitSimulacroDialog(BuildContext context) {
  final localizations = AppLocalizations.of(context);

  return showDialog<SimulacroExitChoice>(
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
                    localizations.exitSimulacroDialogTitle,
                    style: theme.typography.heading.copyWith(
                      color: theme.colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  localizations.exitSimulacroDialogMessage,
                  style: theme.typography.body.copyWith(
                    fontSize: 14.5,
                    height: 1.45,
                    color: theme.colors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.space24),
                AppButton(
                  key: const ValueKey('exit-simulacro-pause-button'),
                  onPressed: () =>
                      Navigator.of(dialogContext)
                          .pop(SimulacroExitChoice.pause),
                  child: Text(localizations.exitSimulacroPause),
                ),
                const SizedBox(height: AppSpacing.space4),
                AppButton(
                  key: const ValueKey('exit-simulacro-discard-button'),
                  kind: AppButtonKind.danger,
                  onPressed: () =>
                      Navigator.of(dialogContext)
                          .pop(SimulacroExitChoice.discard),
                  child: Text(localizations.exitSimulacroDiscard),
                ),
                AppButton(
                  key: const ValueKey('exit-simulacro-cancel-button'),
                  kind: AppButtonKind.quiet,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(localizations.cancel),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
