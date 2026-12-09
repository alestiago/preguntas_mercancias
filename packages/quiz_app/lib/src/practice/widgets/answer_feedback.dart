import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/exam_points_format.dart';
import '../session/question_answer_presentation.dart';

/// Whether the chosen option was right and, when it wasn't, which one was.
///
/// It goes in the footer, next to the action that moves on, so it stays in
/// view however long the question is. Screen readers also hear the correct
/// answer and its rule.
class AnswerVerdictBanner extends StatelessWidget {
  /// Finds the points the answer scored in tests.
  @visibleForTesting
  static const pointsKey = ValueKey('answer-verdict-points');

  const AnswerVerdictBanner({
    super.key,
    required this.question,
    required this.answerPresentation,
    required this.selectedOption,
    this.points,
  });

  final Question question;
  final QuestionAnswerPresentation answerPresentation;
  final QuestionOption selectedOption;

  /// What the answer added or took away, shown at the end when it changed
  /// something. Null to show no points, as when every correct answer is one
  /// point.
  final double? points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final isCorrect = question.isCorrect(selectedOption);
    final correctOptionCode = answerPresentation
        .displayOptionFor(question.correctOption)
        .code;
    final semanticLabel = [
      if (isCorrect)
        l10n.correctAnswerFeedbackTitle
      else
        l10n.incorrectAnswerFeedbackTitle,
      l10n.correctAnswer(correctOptionCode, question.correctAnswer.text),
      if (question.reference case final reference?)
        l10n.questionReference(reference),
      if (_shownPoints case final points?)
        l10n.answerPointsSemantics(ExamPointsFormat.signed(l10n, points)),
    ].join('. ');
    final verdict = Text(
      isCorrect
          ? l10n.correctAnswerFeedbackTitle
          : l10n.incorrectAnswerVerdict(correctOptionCode),
    );

    return AppBanner(
      semanticLabel: semanticLabel,
      icon: Icon(isCorrect ? Icons.check_circle : Icons.cancel),
      style: AppBannerStyle(
        iconColor: isCorrect ? colors.correct : colors.incorrect,
        textStyle: TextStyle(
          color: isCorrect ? colors.onCorrectContainer : colors.incorrect,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: switch (_shownPoints) {
        final points? => Row(
          children: [
            Expanded(child: verdict),
            const SizedBox(width: AppSpacing.space12),
            Text(
              key: AnswerVerdictBanner.pointsKey,
              ExamPointsFormat.signed(l10n, points),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        null => verdict,
      },
    );
  }

  double? get _shownPoints => points == 0 ? null : points;
}

/// The rule an answered question comes from.
///
/// Screen readers hear it with the [AnswerVerdictBanner], so this note isn't
/// announced again.
class AnswerReferenceNote extends StatelessWidget {
  const AnswerReferenceNote({super.key, required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final color = theme.colors.onSurfaceMuted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.menu_book_outlined, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).questionReference(reference),
            style: theme.typography.label.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
