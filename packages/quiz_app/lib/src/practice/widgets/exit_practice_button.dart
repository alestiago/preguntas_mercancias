import 'package:flutter/material.dart';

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
    builder: (dialogContext) => AlertDialog(
      title: Text(localizations.exitSimulacroDialogTitle),
      content: Text(localizations.exitSimulacroDialogMessage),
      actions: [
        TextButton(
          key: const ValueKey('exit-simulacro-cancel-button'),
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(localizations.cancel),
        ),
        TextButton(
          key: const ValueKey('exit-simulacro-discard-button'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () =>
              Navigator.of(dialogContext).pop(SimulacroExitChoice.discard),
          child: Text(localizations.exitSimulacroDiscard),
        ),
        FilledButton(
          key: const ValueKey('exit-simulacro-pause-button'),
          onPressed: () =>
              Navigator.of(dialogContext).pop(SimulacroExitChoice.pause),
          child: Text(localizations.exitSimulacroPause),
        ),
      ],
    ),
  );
}
