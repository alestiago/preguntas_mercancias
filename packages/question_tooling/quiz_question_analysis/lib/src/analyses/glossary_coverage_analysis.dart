import '../report/markdown_report.dart';
import '../report/report.dart';
import 'question_analysis.dart';

/// Which glossary terms appear in the most questions? Tip 15.
final class GlossaryCoverageAnalysis implements QuestionAnalysis {
  const GlossaryCoverageAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final codesByTerm = <String, Set<String>>{};
    for (final question in input.questions.map((q) => q.question)) {
      for (final term in question.promptTerms) {
        codesByTerm.putIfAbsent(term.termId, () => {}).add(question.code);
      }
    }
    final total = input.questions.length;
    final withTerms = input.questions
        .where((q) => q.question.promptTerms.isNotEmpty)
        .length;
    final ranked = codesByTerm.entries.toList()
      ..sort((a, b) => b.value.length - a.value.length);
    final covered = <String>{};
    final coverageAt = <int, double>{};
    for (final (index, entry) in ranked.indexed) {
      covered.addAll(entry.value);
      if (const {10, 20, 50, 100}.contains(index + 1)) {
        coverageAt[index + 1] = covered.length / total;
      }
    }

    return ReportSection(
      id: 'glossary_coverage',
      title: 'The glossary terms that matter most',
      question:
          'Which few glossary terms appear in most questions, so knowing '
          'them pays off most?',
      checkedBy: CheckedBy.script,
      blocks: [
        ReportText(
          input.glossary.terms.isEmpty
              ? 'This bank has no glossary.'
              : '$withTerms of $total questions (${percent(withTerms / total)}) '
                    'contain at least one of the ${input.glossary.terms.length} '
                    'terms. The top terms cover: '
                    '${coverageAt.entries.map((entry) => 'top ${entry.key}, ${percent(entry.value)}').join('; ')}.',
        ),
        CountTable(
          headers: ['Term', 'Questions', 'Share'],
          rows: [
            for (final MapEntry(key: id, value: codes) in ranked.take(25))
              [
                input.glossary.termOf(id)?.term ?? id,
                '${codes.length}',
                percent(codes.length / total),
              ],
          ],
        ),
      ],
    );
  }
}
