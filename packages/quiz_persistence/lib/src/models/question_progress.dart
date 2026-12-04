import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'question_answer_record.dart';

/// Everything answered so far for one question.
final class QuestionProgress extends Equatable {
  const QuestionProgress({
    required this.questionCode,
    required this.section,
    required this.lastSelectedOption,
    required this.correctOption,
    required this.lastAnswerWasCorrect,
    required this.attempts,
    required this.correctAttempts,
    required this.incorrectAttempts,
    required this.firstAnsweredAt,
    required this.lastAnsweredAt,
  });

  /// The progress after [answer], given the progress before it, if the
  /// question was answered before.
  factory QuestionProgress.afterAnswer(
    QuestionAnswerRecord answer, {
    QuestionProgress? previous,
  }) {
    final correct = answer.isCorrect ? 1 : 0;
    return QuestionProgress(
      questionCode: answer.questionCode,
      section: answer.section,
      lastSelectedOption: answer.selectedOption,
      correctOption: answer.correctOption,
      lastAnswerWasCorrect: answer.isCorrect,
      attempts: (previous?.attempts ?? 0) + 1,
      correctAttempts: (previous?.correctAttempts ?? 0) + correct,
      incorrectAttempts: (previous?.incorrectAttempts ?? 0) + 1 - correct,
      firstAnsweredAt: previous?.firstAnsweredAt ?? answer.answeredAt,
      lastAnsweredAt: answer.answeredAt,
    );
  }

  final String questionCode;
  final String section;
  final QuestionOption lastSelectedOption;
  final QuestionOption correctOption;
  final bool lastAnswerWasCorrect;
  final int attempts;
  final int correctAttempts;
  final int incorrectAttempts;
  final DateTime firstAnsweredAt;
  final DateTime lastAnsweredAt;

  @override
  List<Object?> get props => [
    questionCode,
    section,
    lastSelectedOption,
    correctOption,
    lastAnswerWasCorrect,
    attempts,
    correctAttempts,
    incorrectAttempts,
    firstAnsweredAt,
    lastAnsweredAt,
  ];
}
