import 'package:flutter/widgets.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:widgetbook/widgetbook.dart';

/// Knobs for the points of each kind of answer, within the range a preset
/// allows, starting at a penalty of 0.25 per incorrect answer.
PointsExamScoring examScoringKnobs(BuildContext context) {
  double points(String label, double initialValue, double min, double max) {
    final value = context.knobs.double.slider(
      label: label,
      initialValue: initialValue,
      min: min,
      max: max,
      divisions: ((max - min) * 100).round(),
    );
    // A slider step may land a hair off a round value, as 0.30000000000000004.
    return double.parse(value.toStringAsFixed(2));
  }

  return PointsExamScoring(
    correctPoints: points('Points: correct', 1, 0.25, 3),
    incorrectPoints: points('Points: incorrect', -0.25, -1, 0),
    unansweredPoints: points('Points: unanswered', 0, -1, 0),
  );
}
