import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../question_answer_presentation.dart';

/// Whether the chosen option was right and, when it wasn't, which one was.
///
/// It goes in the footer, next to the action that moves on, so it stays in
/// view however long the question is. Screen readers also hear the correct
/// answer and its rule.
class AnswerVerdictBanner extends StatelessWidget {
  const AnswerVerdictBanner({
    super.key,
    required this.question,
    required this.answerPresentation,
    required this.selectedOption,
  });

  final Question question;
  final QuestionAnswerPresentation answerPresentation;
  final QuestionOption selectedOption;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final isCorrect = question.isCorrect(selectedOption);
    final correctOptionCode = answerPresentation
        .displayOptionFor(question.correctOption)
        .code;
    final semanticLabel = [
      if (isCorrect)
        localizations.correctAnswerFeedbackTitle
      else
        localizations.incorrectAnswerFeedbackTitle,
      localizations.correctAnswer(
        correctOptionCode,
        question.correctAnswer.text,
      ),
      if (question.reference case final reference?)
        localizations.questionReference(reference),
    ].join('. ');

    return AppBanner(
      semanticLabel: semanticLabel,
      icon: Icon(isCorrect ? Icons.check_circle : Icons.cancel),
      style: isCorrect
          ? AppBannerStyle(
              backgroundColor: colors.correctContainer,
              side: BorderSide(color: colors.correct),
              iconColor: colors.correct,
              textStyle: TextStyle(
                color: colors.onCorrectContainer,
                fontWeight: AppTypography.emphasizedWeight,
              ),
            )
          : AppBannerStyle(
              backgroundColor: colors.incorrectContainer,
              side: BorderSide(color: colors.incorrect),
              iconColor: colors.incorrect,
              textStyle: TextStyle(
                color: colors.onIncorrectContainer,
                fontWeight: AppTypography.emphasizedWeight,
              ),
            ),
      child: Text(
        isCorrect
            ? localizations.correctAnswerFeedbackTitle
            : localizations.incorrectAnswerVerdict(correctOptionCode),
      ),
    );
  }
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
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.menu_book_outlined, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).questionReference(reference),
            style: TextStyle(color: color, height: 1.3),
          ),
        ),
      ],
    );
  }
}
