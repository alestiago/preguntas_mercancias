import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../practice_question_policy.dart';
import '../session_question_status_localizations.dart';

class SessionQuestionStatusBadge extends StatelessWidget {
  const SessionQuestionStatusBadge.navigation({super.key, required this.status})
    : _unansweredIcon = Icons.radio_button_unchecked;

  const SessionQuestionStatusBadge.summary({super.key, required this.status})
    : _unansweredIcon = Icons.horizontal_rule;

  final SessionQuestionStatus status;
  final IconData _unansweredIcon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      SessionQuestionStatus.unanswered => colorScheme.onSurfaceVariant,
      SessionQuestionStatus.correct => UiKitTheme.of(context).colors.correct,
      SessionQuestionStatus.incorrect => colorScheme.error,
    };
    final icon = switch (status) {
      SessionQuestionStatus.unanswered => _unansweredIcon,
      SessionQuestionStatus.correct => Icons.check,
      SessionQuestionStatus.incorrect => Icons.close,
    };

    return AppStatusBadge(
      semanticLabel: status.localizedLabel(AppLocalizations.of(context)),
      style: AppStatusBadgeStyle(color: color),
      child: Icon(icon),
    );
  }
}
