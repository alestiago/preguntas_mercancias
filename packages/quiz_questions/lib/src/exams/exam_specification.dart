import 'package:equatable/equatable.dart';

/// The rules of one exam.
///
/// Each rule is a sealed type with only the variants that the app supports, so
/// a bank cannot ask for a rule that would be ignored. To support a new one,
/// add a variant: the compiler points to every place that must handle it.
final class ExamSpecification extends Equatable {
  const ExamSpecification({
    required this.id,
    required this.questionCount,
    this.draw = const BalancedBySectionExamDraw(),
    this.timeLimit = const NoExamTimeLimit(),
    this.scoring = const CountCorrectExamScoring(),
    this.feedback = const EndOfExamFeedback(),
  }) : assert(questionCount > 0, 'An exam needs at least one question.');

  final String id;

  /// How many questions to draw. An exam has fewer if the bank does.
  final int questionCount;
  final ExamDraw draw;
  final ExamTimeLimit timeLimit;
  final ExamScoring scoring;
  final ExamFeedback feedback;

  @override
  List<Object?> get props => [
    ExamSpecification,
    id,
    questionCount,
    draw,
    timeLimit,
    scoring,
    feedback,
  ];
}

/// How an exam's questions are chosen.
sealed class ExamDraw extends Equatable {
  const ExamDraw();

  @override
  List<Object?> get props => [runtimeType];
}

/// As many questions from each section as possible.
final class BalancedBySectionExamDraw extends ExamDraw {
  const BalancedBySectionExamDraw();
}

/// How long an exam may take.
sealed class ExamTimeLimit extends Equatable {
  const ExamTimeLimit();

  @override
  List<Object?> get props => [runtimeType];
}

/// The time is shown, but nothing ends the exam.
final class NoExamTimeLimit extends ExamTimeLimit {
  const NoExamTimeLimit();
}

/// How an exam's answers become a score.
sealed class ExamScoring extends Equatable {
  const ExamScoring();

  /// The score as a fraction of the best possible one.
  double scoreRatio({
    required int correctCount,
    required int incorrectCount,
    required int unansweredCount,
  });

  @override
  List<Object?> get props => [runtimeType];
}

/// Correct answers count. Incorrect and unanswered ones don't subtract.
final class CountCorrectExamScoring extends ExamScoring {
  const CountCorrectExamScoring();

  @override
  double scoreRatio({
    required int correctCount,
    required int incorrectCount,
    required int unansweredCount,
  }) {
    final totalCount = correctCount + incorrectCount + unansweredCount;
    return totalCount == 0 ? 0 : correctCount / totalCount;
  }
}

/// When the person taking an exam learns whether an answer was right.
sealed class ExamFeedback extends Equatable {
  const ExamFeedback();

  @override
  List<Object?> get props => [runtimeType];
}

/// Right after each answer, as in practice.
final class ImmediateExamFeedback extends ExamFeedback {
  const ImmediateExamFeedback();
}

/// Only in the summary, as in a real exam.
final class EndOfExamFeedback extends ExamFeedback {
  const EndOfExamFeedback();
}
