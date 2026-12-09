import '../report/markdown_report.dart';
import '../report/report.dart';
import 'question_analysis.dart';

/// How much of the bank is each section? Tip 17.
final class SectionWeightAnalysis implements QuestionAnalysis {
  const SectionWeightAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final total = input.questions.length;
    final counts = <String, int>{};
    for (final question in input.questions) {
      counts.update(
        question.question.section,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    return ReportSection(
      id: 'section_weight',
      title: 'The weight of each section',
      question: 'Which sections hold most of the questions?',
      checkedBy: CheckedBy.script,
      blocks: [
        CountTable(
          headers: ['Section', 'Questions', 'Share'],
          rows: [
            for (final section in input.manifest.sections)
              [
                '${section.code} ${section.title ?? ''}'.trim(),
                '${counts[section.code] ?? 0}',
                percent((counts[section.code] ?? 0) / total),
              ],
          ],
        ),
      ],
    );
  }
}
