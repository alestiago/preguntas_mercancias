import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'exam_result_settings.dart';

/// A finished exam, saved with the score that was shown when it finished.
///
/// Its questions are stored apart, as [ExamResultQuestionRecord]s, so that a
/// list of results doesn't load every question.
final class ExamResultRecord extends Equatable {
  ExamResultRecord({
    required this.id,
    required this.examId,
    required this.settings,
    required this.startedAt,
    required this.finishedAt,
    required this.elapsedTime,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.scoreRatio,
    this.passed,
  }) {
    RangeError.checkNotNegative(correctCount, 'correctCount');
    RangeError.checkNotNegative(incorrectCount, 'incorrectCount');
    RangeError.checkNotNegative(unansweredCount, 'unansweredCount');
    if (scoreRatio.isNaN || scoreRatio < 0 || scoreRatio > 1) {
      throw RangeError.value(scoreRatio, 'scoreRatio', 'Must be from 0 to 1.');
    }
  }

  /// The exam session id, which its answers carry as `examSessionId`.
  final int id;

  /// The `ExamSpecification.id` the exam followed: the bank's exam, or the
  /// preset it was built from.
  final String examId;

  /// A copy of the settings the exam followed.
  final ExamResultSettings settings;
  final DateTime startedAt;
  final DateTime finishedAt;
  final Duration elapsedTime;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;

  /// The score as a fraction of the best possible one, frozen when the exam
  /// finished. A later change to the scoring rules doesn't rewrite it.
  final double scoreRatio;

  /// Whether the exam was passed, or null when its exam had no passing
  /// criterion.
  final bool? passed;

  int get questionCount => correctCount + incorrectCount + unansweredCount;

  /// The points it scored under the scoring its [settings] kept. Negative
  /// when its mistakes cost more than its correct answers gave, while
  /// [scoreRatio] stops at 0.
  double get points => settings.scoring.points(
    correctCount: correctCount,
    incorrectCount: incorrectCount,
    unansweredCount: unansweredCount,
  );

  /// The points it would have scored with every question correct.
  double get maxPoints => settings.scoring.maxPoints(questionCount);

  /// Throws an [ArgumentError] unless [questions] add up to this result's
  /// counts. Stores call it before saving.
  void checkQuestions(List<ExamResultQuestionRecord> questions) {
    final correct = questions.where((question) => question.isCorrect).length;
    final unanswered = questions
        .where((question) => !question.isAnswered)
        .length;
    final incorrect = questions.length - correct - unanswered;
    if (correct != correctCount ||
        incorrect != incorrectCount ||
        unanswered != unansweredCount) {
      throw ArgumentError.value(
        questions,
        'questions',
        'Expected $correctCount correct, $incorrectCount incorrect and '
            '$unansweredCount unanswered questions, but got $correct, '
            '$incorrect and $unanswered.',
      );
    }
  }

  @override
  List<Object?> get props => [
    id,
    examId,
    settings,
    startedAt,
    finishedAt,
    elapsedTime,
    correctCount,
    incorrectCount,
    unansweredCount,
    scoreRatio,
    passed,
  ];
}

/// One question of a saved exam.
final class ExamResultQuestionRecord extends Equatable {
  const ExamResultQuestionRecord({
    required this.questionCode,
    required this.section,
    required this.selectedOption,
    required this.correctOption,
  });

  final String questionCode;
  final String section;

  /// The chosen option, or null when the question was left unanswered.
  final QuestionOption? selectedOption;

  /// Copied when the exam finished, so the result still scores if the
  /// question later leaves the bank.
  final QuestionOption correctOption;

  bool get isAnswered => selectedOption != null;

  bool get isCorrect => selectedOption == correctOption;

  @override
  List<Object?> get props => [
    questionCode,
    section,
    selectedOption,
    correctOption,
  ];
}
