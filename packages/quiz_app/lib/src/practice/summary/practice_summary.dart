import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../shared/exam_settings.dart' as shared show scoresInPoints;
import '../session/practice_session.dart';

/// A frozen result from a completed practice session.
///
/// It holds plain data, so a result can be rebuilt without a live session,
/// for example from a saved simulacro whose questions may have left the bank.
/// The score is frozen too: a later change to the scoring rules doesn't
/// change it.
final class PracticeSummary extends Equatable {
  factory PracticeSummary({
    required Iterable<PracticeSummaryQuestion> questions,
    required Duration elapsedTime,
    required double scoreRatio,
    ExamScoring scoring = const PointsExamScoring(),
  }) {
    return PracticeSummary._(
      questions: List.unmodifiable(questions),
      elapsedTime: elapsedTime,
      scoreRatio: scoreRatio,
      scoring: scoring,
    );
  }

  /// Freezes the result of [session] as it is now, scored with [scoring].
  factory PracticeSummary.fromSession({
    required PracticeSession session,
    required Duration elapsedTime,
    ExamScoring scoring = const PointsExamScoring(),
  }) {
    final answers = session.answers;
    final questions = [
      for (final question in session.questions.questions)
        PracticeSummaryQuestion.of(
          question,
          selectedOption: answers.selectedOptionFor(question),
        ),
    ];
    final correctCount = questions.where((q) => q.isCorrect).length;
    final unansweredCount = questions.where((q) => !q.isAnswered).length;
    final incorrectCount = questions.length - correctCount - unansweredCount;
    if (answers.correctAttemptCount < correctCount) {
      throw ArgumentError.value(
        answers.correctAttemptCount,
        'session.answers.correctAttemptCount',
        'Cannot be lower than the number of correctly answered questions.',
      );
    }
    if (answers.incorrectAttemptCount < incorrectCount) {
      throw ArgumentError.value(
        answers.incorrectAttemptCount,
        'session.answers.incorrectAttemptCount',
        'Cannot be lower than the number of incorrectly answered questions.',
      );
    }

    return PracticeSummary(
      questions: questions,
      elapsedTime: elapsedTime,
      scoring: scoring,
      scoreRatio: scoring.scoreRatio(
        correctCount: correctCount,
        incorrectCount: incorrectCount,
        unansweredCount: unansweredCount,
      ),
    );
  }

  const PracticeSummary._({
    required this.questions,
    required this.elapsedTime,
    required this.scoreRatio,
    required this.scoring,
  });

  /// The questions in the order they were asked.
  final List<PracticeSummaryQuestion> questions;
  final Duration elapsedTime;

  /// The score as a fraction of the best possible one.
  final double scoreRatio;

  /// How its answers became [points]: counting correct answers, unless a
  /// simulacro's preset scores otherwise.
  final ExamScoring scoring;

  /// The points its answers add up to, which may be below zero.
  double get points => scoring.points(
    correctCount: correctQuestionCount,
    incorrectCount: incorrectQuestionCount,
    unansweredCount: unansweredQuestionCount,
  );

  /// The points of answering every question correctly.
  double get maxPoints => scoring.maxPoints(totalQuestionCount);

  /// Whether it scores other than one point per correct answer, so its
  /// points say more than its count of correct answers.
  bool get scoresInPoints => shared.scoresInPoints(scoring);

  int get totalQuestionCount => questions.length;

  int get answeredQuestionCount => questions.where((q) => q.isAnswered).length;

  int get correctQuestionCount => questions.where((q) => q.isCorrect).length;

  int get incorrectQuestionCount =>
      answeredQuestionCount - correctQuestionCount;

  int get unansweredQuestionCount => totalQuestionCount - answeredQuestionCount;

  @override
  List<Object?> get props => [questions, elapsedTime, scoreRatio, scoring];
}

/// One question of a [PracticeSummary] and its frozen result.
final class PracticeSummaryQuestion extends Equatable {
  const PracticeSummaryQuestion({
    required this.questionCode,
    required this.section,
    required this.correctOption,
    required this.selectedOption,
    required this.question,
  });

  /// [question] answered with [selectedOption], or left unanswered.
  PracticeSummaryQuestion.of(
    Question this.question, {
    required this.selectedOption,
  }) : questionCode = question.code,
       section = question.section,
       correctOption = question.correctOption;

  final String questionCode;
  final String section;

  /// Kept apart from [question], so the result still scores when the
  /// question is no longer in the bank.
  final QuestionOption correctOption;

  /// The chosen option, or null when the question was left unanswered.
  final QuestionOption? selectedOption;

  /// The question, or null when it is no longer in the bank.
  final Question? question;

  bool get isAnswered => selectedOption != null;

  bool get isCorrect => selectedOption == correctOption;

  @override
  List<Object?> get props => [
    questionCode,
    section,
    correctOption,
    selectedOption,
    question,
  ];
}
