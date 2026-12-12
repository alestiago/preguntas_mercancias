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
    this.scoring = const PointsExamScoring(),
    this.feedback = const EndOfExamFeedback(),
    this.termDefinitions = const HiddenExamTermDefinitions(),
  }) : assert(questionCount > 0, 'An exam needs at least one question.');

  final String id;

  /// How many questions to draw. An exam has fewer if the bank does.
  final int questionCount;
  final ExamDraw draw;
  final ExamTimeLimit timeLimit;
  final ExamScoring scoring;
  final ExamFeedback feedback;

  /// Whether the prompts link their glossary terms. By default they don't, as
  /// in a real exam.
  final ExamTermDefinitions termDefinitions;

  @override
  List<Object?> get props => [
    id,
    questionCount,
    draw,
    timeLimit,
    scoring,
    feedback,
    termDefinitions,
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

/// First the questions the user has never answered, balanced by section as
/// [BalancedBySectionExamDraw] does. When there aren't enough, the rest are
/// drawn from the other questions in the same way.
final class UnansweredFirstExamDraw extends ExamDraw {
  const UnansweredFirstExamDraw();
}

/// First the user's mistakes, balanced by section as
/// [BalancedBySectionExamDraw] does. When there aren't enough, the rest are
/// drawn from the other questions in the same way.
///
/// Which questions are mistakes is the caller's to say: `drawExamQuestions`
/// takes their codes.
final class MistakesFirstExamDraw extends ExamDraw {
  const MistakesFirstExamDraw();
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

  /// The points of an exam with these answers. Negative when its mistakes
  /// cost more than its correct answers give.
  double points({
    required int correctCount,
    required int incorrectCount,
    required int unansweredCount,
  });

  /// The points of an exam of [questionCount] questions, all correct.
  double maxPoints(int questionCount);

  /// The score as a fraction of the best possible one, from 0 to 1: a
  /// negative score counts as 0, and an exam without questions scores 0.
  double scoreRatio({
    required int correctCount,
    required int incorrectCount,
    required int unansweredCount,
  }) {
    final maximum = maxPoints(correctCount + incorrectCount + unansweredCount);
    if (maximum <= 0) {
      return 0;
    }
    final scored = points(
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
    );
    return (scored / maximum).clamp(0, 1).toDouble();
  }
}

/// Each correct, incorrect and unanswered question adds its points, such as
/// +1, −0.25 and 0.
///
/// The defaults count correct answers: incorrect and unanswered ones neither
/// add nor subtract.
final class PointsExamScoring extends ExamScoring {
  const PointsExamScoring({
    this.correctPoints = 1,
    this.incorrectPoints = 0,
    this.unansweredPoints = 0,
  }) : assert(correctPoints > 0, 'A correct answer must add points.'),
       assert(incorrectPoints <= 0, 'An incorrect answer cannot add points.'),
       assert(unansweredPoints <= 0, 'A blank cannot add points.');

  final double correctPoints;

  /// Zero or less.
  final double incorrectPoints;

  /// Zero or less.
  final double unansweredPoints;

  @override
  double points({
    required int correctCount,
    required int incorrectCount,
    required int unansweredCount,
  }) {
    return _withoutRoundingError(
      correctCount * correctPoints +
          incorrectCount * incorrectPoints +
          unansweredCount * unansweredPoints,
    );
  }

  @override
  double maxPoints(int questionCount) {
    return _withoutRoundingError(questionCount * correctPoints);
  }

  @override
  List<Object?> get props => [correctPoints, incorrectPoints, unansweredPoints];
}

/// [value] without the binary rounding error of decimal points: 3 × −0.1 is
/// −0.3, not −0.30000000000000004.
double _withoutRoundingError(double value) {
  return double.parse(value.toStringAsFixed(6));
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

/// Whether the definitions of glossary terms (ADR 0010) can be read during an
/// exam. Only banks with a glossary have terms to define.
sealed class ExamTermDefinitions extends Equatable {
  const ExamTermDefinitions();

  @override
  List<Object?> get props => [runtimeType];
}

/// Prompts underline their terms, and tapping one shows its definition, as in
/// practice.
final class AvailableExamTermDefinitions extends ExamTermDefinitions {
  const AvailableExamTermDefinitions();
}

/// Prompts show as plain text, as in a real exam.
final class HiddenExamTermDefinitions extends ExamTermDefinitions {
  const HiddenExamTermDefinitions();
}
