import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../practice_question_policy.dart';
import '../session_question_status_localizations.dart';

class SessionQuestionStatusBadge extends StatelessWidget {
  /// With [showsResult] false, an answered question only shows that it was
  /// answered.
  const SessionQuestionStatusBadge.navigation({
    super.key,
    required this.status,
    this.showsResult = true,
  }) : _unansweredIcon = Icons.radio_button_unchecked;

  const SessionQuestionStatusBadge.summary({super.key, required this.status})
    : _unansweredIcon = Icons.horizontal_rule,
      showsResult = true;

  final SessionQuestionStatus status;
  final bool showsResult;
  final IconData _unansweredIcon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      SessionQuestionStatus.unanswered => colorScheme.onSurfaceVariant,
      _ when !showsResult => colorScheme.primary,
      SessionQuestionStatus.correct => UiKitTheme.of(context).colors.correct,
      SessionQuestionStatus.incorrect => colorScheme.error,
    };
    final icon = switch (status) {
      SessionQuestionStatus.unanswered => _unansweredIcon,
      _ when !showsResult => Icons.radio_button_checked,
      SessionQuestionStatus.correct => Icons.check,
      SessionQuestionStatus.incorrect => Icons.close,
    };

    return AppStatusBadge(
      semanticLabel: status.localizedLabel(
        AppLocalizations.of(context),
        showsResult: showsResult,
      ),
      style: AppStatusBadgeStyle(color: color),
      child: Icon(icon),
    );
  }
}
