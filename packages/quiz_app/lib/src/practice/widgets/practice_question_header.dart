import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

class PracticeQuestionHeader extends StatelessWidget {
  /// Finds the button that opens the question list in tests.
  static const navigatorButtonKey = ValueKey('question-navigation-open-button');

  const PracticeQuestionHeader({
    super.key,
    required this.question,
    required this.currentQuestionNumber,
    required this.questionCount,
    required this.onOpenQuestionNavigator,
  });

  final Question question;
  final int currentQuestionNumber;
  final int questionCount;
  final VoidCallback? onOpenQuestionNavigator;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final progressLabel = l10n.questionProgress(
      currentQuestionNumber,
      questionCount,
    );

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        Text(
          question.code,
          style: theme.typography.code.copyWith(
            color: theme.colors.onSurfaceMuted,
          ),
        ),
        _QuestionProgressLabel(
          label: progressLabel,
          onOpenQuestionNavigator: onOpenQuestionNavigator,
        ),
      ],
    );
  }
}

class _QuestionProgressLabel extends StatelessWidget {
  const _QuestionProgressLabel({
    required this.label,
    required this.onOpenQuestionNavigator,
  });

  final String label;
  final VoidCallback? onOpenQuestionNavigator;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final labelStyle = theme.typography.label.copyWith(
      color: theme.colors.onSurfaceMuted,
      fontWeight: onOpenQuestionNavigator == null
          ? FontWeight.w500
          : FontWeight.w600,
    );

    if (onOpenQuestionNavigator == null) {
      return Text(label, style: labelStyle);
    }

    return Semantics(
      button: true,
      label: '$label. ${l10n.questionNavigationOpen}',
      excludeSemantics: true,
      onTap: onOpenQuestionNavigator,
      child: Tooltip(
        message: l10n.questionNavigationOpen,
        child: InkWell(
          key: PracticeQuestionHeader.navigatorButtonKey,
          borderRadius: BorderRadius.circular(AppLayout.pillRadius),
          onTap: onOpenQuestionNavigator,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(label, style: labelStyle),
                Icon(
                  Icons.grid_view,
                  size: 16,
                  color: theme.colors.onSurfaceMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
