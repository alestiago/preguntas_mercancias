import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import '../report/report.dart';
import 'question_analysis.dart';

/// Does guessing pay off under the exam's scoring? Tip 18.
///
/// Reads the bank's exam rules, not its questions.
final class GuessingAnalysis implements QuestionAnalysis {
  const GuessingAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final rows = <List<String>>[];
    final notes = <String>[];
    for (final exam in input.manifest.exams) {
      for (final remaining in const [4, 3, 2]) {
        final (:expected, :advice) = _guess(exam.scoring, remaining);
        rows.add([exam.id, '$remaining', expected.toStringAsFixed(2), advice]);
      }
      notes.add(switch (exam.scoring) {
        PointsExamScoring(:final incorrectPoints, :final unansweredPoints)
            when incorrectPoints == 0 && unansweredPoints == 0 =>
          '`${exam.id}`: wrong answers subtract nothing, so a blank always '
              'scores less than a guess.',
        PointsExamScoring(
          :final correctPoints,
          :final incorrectPoints,
          :final unansweredPoints,
        ) =>
          '`${exam.id}`: a correct answer adds $correctPoints, a wrong one '
              '$incorrectPoints and a blank $unansweredPoints, so a guess pays '
              'off only when few answers are left.',
      });
    }

    return ReportSection(
      id: 'guessing',
      title: 'Whether to guess',
      question:
          'When unsure, is it better to guess or to leave the question blank?',
      checkedBy: CheckedBy.script,
      blocks: [
        CountTable(
          headers: [
            'Exam',
            'Answers left after ruling out',
            'Expected points per guess (blank = 0)',
            'Advice',
          ],
          rows: rows,
        ),
        ReportText(notes.join('\n\n')),
        const ReportText(
          'This follows the scoring in the bank\'s `ExamSpecification`. Check '
          'it against the official exam rules before showing the tip: a real '
          'exam that subtracts for wrong answers must say so in its '
          '`PointsExamScoring`.',
        ),
      ],
    );
  }

  // Exhaustive over ExamScoring: a new scoring rule must say how guessing
  // works under it.
  ({double expected, String advice}) _guess(
    ExamScoring scoring,
    int remaining,
  ) {
    return switch (scoring) {
      PointsExamScoring(
        :final correctPoints,
        :final incorrectPoints,
        :final unansweredPoints,
      ) =>
        _adviseOnPoints(
          expected:
              correctPoints / remaining +
              incorrectPoints * (remaining - 1) / remaining,
          blank: unansweredPoints,
        ),
    };
  }

  ({double expected, String advice}) _adviseOnPoints({
    required double expected,
    required double blank,
  }) {
    final advice = expected > blank
        ? 'Always answer'
        : expected < blank
        ? 'Leave it blank'
        : 'Either';
    return (expected: expected, advice: advice);
  }
}
