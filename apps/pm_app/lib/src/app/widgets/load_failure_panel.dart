import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

/// Tells the user that something failed to load and lets them retry.
class LoadFailurePanel extends StatelessWidget {
  const LoadFailurePanel({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final Widget message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppMessagePanel(
      style: AppMessagePanelStyle(
        iconColor: Theme.of(context).colorScheme.error,
      ),
      icon: const Icon(Icons.error_outline),
      message: message,
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: Text(AppLocalizations.of(context).retry),
      ),
    );
  }
}
