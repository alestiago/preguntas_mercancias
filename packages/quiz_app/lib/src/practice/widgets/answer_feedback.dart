import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../question_answer_presentation.dart';

class AnswerFeedbackSwitcher extends StatelessWidget {
  const AnswerFeedbackSwitcher({
    super.key,
    required this.answered,
    required this.question,
    required this.answerPresentation,
    required this.selectedOption,
  });

  final bool answered;
  final Question question;
  final QuestionAnswerPresentation answerPresentation;
  final QuestionOption? selectedOption;

  @override
  Widget build(BuildContext context) {
    final selectedOption = this.selectedOption;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: answered && selectedOption != null
          ? _AnswerFeedback(
              key: ValueKey(selectedOption),
              question: question,
              answerPresentation: answerPresentation,
              selectedOption: selectedOption,
            )
          : const SizedBox.shrink(),
    );
  }
}

class _AnswerFeedback extends StatelessWidget {
  const _AnswerFeedback({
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
    final isCorrect = question.isCorrect(selectedOption);
    final correctDisplayOption = answerPresentation.displayOptionFor(
      question.correctOption,
    );
    final feedbackTitle = isCorrect
        ? localizations.correctAnswerFeedbackTitle
        : localizations.incorrectAnswerFeedbackTitle;
    final correctAnswerDescription = localizations.correctAnswer(
      correctDisplayOption.code,
      question.correctAnswer.text,
    );
    final reference = switch (question.reference) {
      final reference? => localizations.questionReference(reference),
      null => null,
    };
    final feedbackStyle = _AnswerFeedbackStyle.forResult(
      colorScheme: Theme.of(context).colorScheme,
      resultColors: UiKitTheme.of(context).colors,
      isCorrect: isCorrect,
    );

    return Semantics(
      container: true,
      liveRegion: true,
      label: [feedbackTitle, correctAnswerDescription, ?reference].join('. '),
      child: ExcludeSemantics(
        child: AppSurface(
          style: AppSurfaceStyle(
            color: feedbackStyle.backgroundColor,
            side: BorderSide(color: feedbackStyle.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AnswerFeedbackHeader(
                title: feedbackTitle,
                icon: feedbackStyle.icon,
                foregroundColor: feedbackStyle.foregroundColor,
              ),
              const SizedBox(height: 10),
              _CorrectAnswerDetails(
                correctAnswerDescription: correctAnswerDescription,
                reference: reference,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerFeedbackHeader extends StatelessWidget {
  const _AnswerFeedbackHeader({
    required this.title,
    required this.icon,
    required this.foregroundColor,
  });

  final String title;
  final IconData icon;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: foregroundColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 18,
              fontWeight: AppTypography.strongWeight,
            ),
          ),
        ),
      ],
    );
  }
}

class _CorrectAnswerDetails extends StatelessWidget {
  const _CorrectAnswerDetails({
    required this.correctAnswerDescription,
    required this.reference,
  });

  final String correctAnswerDescription;
  final String? reference;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          correctAnswerDescription,
          style: const TextStyle(fontWeight: FontWeight.w600, height: 1.25),
        ),
        if (reference case final reference?) ...[
          const SizedBox(height: 8),
          Text(
            reference,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ],
    );
  }
}

final class _AnswerFeedbackStyle {
  const _AnswerFeedbackStyle({
    required this.icon,
    required this.borderColor,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color borderColor;
  final Color backgroundColor;
  final Color foregroundColor;

  factory _AnswerFeedbackStyle.forResult({
    required ColorScheme colorScheme,
    required UiKitColors resultColors,
    required bool isCorrect,
  }) {
    return isCorrect
        ? _AnswerFeedbackStyle(
            icon: Icons.check_circle,
            borderColor: resultColors.correct,
            backgroundColor: resultColors.correctContainer,
            foregroundColor: resultColors.onCorrectContainer,
          )
        : _AnswerFeedbackStyle(
            icon: Icons.cancel,
            borderColor: colorScheme.error,
            backgroundColor: colorScheme.errorContainer,
            foregroundColor: colorScheme.onErrorContainer,
          );
  }
}
