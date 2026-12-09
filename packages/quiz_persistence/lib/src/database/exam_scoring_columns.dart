import 'package:quiz_questions/quiz_questions.dart';

// How an `ExamScoring` is stored: as the points of each correct, incorrect
// and unanswered question, in three columns.

/// The points that [scoring] gives each kind of answer.
({double correct, double incorrect, double unanswered}) examScoringPoints(
  ExamScoring scoring,
) {
  return switch (scoring) {
    PointsExamScoring(
      :final correctPoints,
      :final incorrectPoints,
      :final unansweredPoints,
    ) =>
      (
        correct: correctPoints,
        incorrect: incorrectPoints,
        unanswered: unansweredPoints,
      ),
  };
}

/// The scoring stored as these points. Throws a [FormatException] for points
/// that no scoring gives.
ExamScoring examScoringFromPoints({
  required double correct,
  required double incorrect,
  required double unanswered,
}) {
  if (!(correct > 0) || !(incorrect <= 0) || !(unanswered <= 0)) {
    throw FormatException(
      'Exam scoring points out of range.',
      '$correct, $incorrect, $unanswered',
    );
  }
  return PointsExamScoring(
    correctPoints: correct,
    incorrectPoints: incorrect,
    unansweredPoints: unanswered,
  );
}
