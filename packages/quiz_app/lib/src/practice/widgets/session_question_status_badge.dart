import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../session/practice_question_policy.dart';
import 'session_question_status_localizations.dart';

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
    final colors = UiKitTheme.of(context).colors;
    final (color, background) = switch (status) {
      SessionQuestionStatus.unanswered => (
        colors.onSurfaceMuted,
        colors.surfaceMuted,
      ),
      _ when !showsResult => (colors.accent, colors.accentContainer),
      SessionQuestionStatus.correct => (
        colors.correct,
        colors.correctContainer,
      ),
      SessionQuestionStatus.incorrect => (
        colors.incorrect,
        colors.incorrectContainer,
      ),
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
      style: AppStatusBadgeStyle(
        color: color,
        backgroundColor: background,
        radius: 15,
        iconSize: 17,
      ),
      child: Icon(icon),
    );
  }
}
