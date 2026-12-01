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

Future<bool> showExitPracticeConfirmationDialog(BuildContext context) {
  final localizations = AppLocalizations.of(context);

  return AppConfirmDialog.show(
    context,
    title: Text(localizations.exitSimulacroConfirmationTitle),
    content: Text(localizations.exitSimulacroConfirmationMessage),
    cancelLabel: Text(localizations.cancel),
    confirmLabel: Text(localizations.exitSimulacro),
  );
}
