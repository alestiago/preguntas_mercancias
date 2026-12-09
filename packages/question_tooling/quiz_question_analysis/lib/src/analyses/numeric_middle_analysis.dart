import '../analyzed_question.dart';
import '../classification/numeric_option.dart';
import '../report/report.dart';
import '../statistics/proportion.dart';
import 'question_analysis.dart';

/// When every answer is a quantity, is the key one of the two in the middle?
/// Tip 8.
final class NumericMiddleAnalysis implements QuestionAnalysis {
  const NumericMiddleAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    // The rank of the key among the four values: 0 is the smallest.
    final keyRanks = <int>[];
    final examples = <String>[];
    for (final AnalyzedQuestion(:question) in input.questions) {
      final options = rankableNumericOptions(
        question.answers.map((answer) => answer.text),
      );
      if (options == null) {
        continue;
      }
      final keyValue =
          options[question.answers.indexOf(question.correctAnswer)].value;
      final sorted = options.map((option) => option.value).toList()..sort();
      keyRanks.add(sorted.indexOf(keyValue));
      if (examples.length < 5) {
        examples.add(
          '${question.code} (${question.answers.map((a) => a.text).join(' / ')}; key ${question.correctAnswer.text})',
        );
      }
    }
    Proportion share(bool Function(int rank) hit, double chance) => Proportion(
      hits: keyRanks.where(hit).length,
      total: keyRanks.length,
      chance: chance,
    );
    final top = keyRanks.isEmpty ? 0 : 3;

    return ReportSection(
      id: 'numeric_middle',
      title: 'Numeric answers: the middle values',
      question:
          'When all four answers are quantities in the same unit, is the key '
          'one of the two middle values?',
      checkedBy: CheckedBy.script,
      blocks: [
        ProportionTable([
          ProportionRow(
            'Key is one of the two middle values',
            share((rank) => rank == 1 || rank == 2, 0.5),
          ),
          ProportionRow(
            'Key is the smallest',
            share((rank) => rank == 0, 0.25),
          ),
          ProportionRow(
            'Key is the largest',
            share((rank) => rank == top, 0.25),
          ),
        ]),
        if (examples.isNotEmpty)
          ReportText('Examples: ${examples.join('; ')}.'),
      ],
    );
  }
}
