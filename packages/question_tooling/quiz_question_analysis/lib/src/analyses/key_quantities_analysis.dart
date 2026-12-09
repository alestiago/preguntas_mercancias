import '../classification/numeric_option.dart';
import '../report/report.dart';
import 'question_analysis.dart';

/// Which quantities (deadlines, amounts, limits) are the answer most often?
/// Tip 12.
///
/// Lists the candidates; turning one into a fact ("the deadline for X is 15
/// days") needs someone to read its questions.
final class KeyQuantitiesAnalysis implements QuestionAnalysis {
  const KeyQuantitiesAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final inKeys = <Quantity, Set<String>>{};
    final inOthers = <Quantity, int>{};
    final sections = <Quantity, Map<String, int>>{};
    for (final question in input.questions.map((q) => q.question)) {
      for (final answer in question.answers) {
        final quantities = quantitiesIn(answer.text).toSet();
        for (final quantity in quantities) {
          if (answer.option == question.correctOption) {
            inKeys.putIfAbsent(quantity, () => {}).add(question.code);
            sections
                .putIfAbsent(quantity, () => {})
                .update(
                  question.section,
                  (count) => count + 1,
                  ifAbsent: () => 1,
                );
          } else {
            inOthers.update(quantity, (count) => count + 1, ifAbsent: () => 1);
          }
        }
      }
    }
    final ranked = inKeys.entries.toList()
      ..sort((a, b) => b.value.length - a.value.length);

    String topSection(Quantity quantity) {
      final entries = sections[quantity]!.entries.toList()
        ..sort((a, b) => b.value - a.value);
      return entries.first.key;
    }

    return ReportSection(
      id: 'key_quantities',
      title: 'Quantities worth memorising',
      question:
          'Which deadlines, amounts and limits are the answer most often, so '
          'they are worth learning as facts?',
      checkedBy: CheckedBy.scriptAndLlm,
      blocks: [
        const ReportText(
          'A quantity in many keys and few wrong answers is a fact the bank '
          'keeps asking about. One that is just as common in wrong answers is '
          'a favourite distractor.',
        ),
        CountTable(
          headers: [
            'Quantity',
            'In keys',
            'In wrong answers',
            'Main section',
            'Examples',
          ],
          rows: [
            for (final MapEntry(key: quantity, value: codes) in ranked.take(40))
              [
                quantity.label,
                '${codes.length}',
                '${inOthers[quantity] ?? 0}',
                topSection(quantity),
                codes.take(4).join(', '),
              ],
          ],
        ),
      ],
    );
  }
}
