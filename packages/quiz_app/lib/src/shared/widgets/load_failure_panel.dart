import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../app/quiz_app_illustrations.dart';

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
      illustration: QuizAppIllustrations.of(context).loadFailure,
      icon: const Icon(Icons.cloud_off_outlined),
      message: message,
      action: AppButton(
        kind: AppButtonKind.secondary,
        onPressed: onRetry,
        leading: const Icon(Icons.refresh),
        child: Text(AppLocalizations.of(context).retry),
      ),
    );
  }
}
