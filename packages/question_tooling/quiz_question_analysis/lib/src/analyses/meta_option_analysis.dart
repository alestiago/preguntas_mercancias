import '../classification/meta_option.dart';
import '../report/report.dart';
import '../text/spanish_text.dart';
import 'question_analysis.dart';

/// When "Todas son correctas" (or "Ninguna", or "A y B") is an answer, how
/// often is it the key? Tips 4 and 5.
final class MetaOptionAnalysis implements QuestionAnalysis {
  const MetaOptionAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final blocks = <ReportBlock>[];
    for (final kind in MetaOption.values) {
      final title = switch (kind) {
        MetaOption.allCorrect => '"All are correct"',
        MetaOption.noneCorrect => '"None is correct"',
        MetaOption.combination =>
          '"A and B are correct" and other combinations',
      };
      final rows = rowsByPolarity(
        input.questions,
        // Exactly one, so "it is the key" has one meaning.
        qualifies: (question) =>
            question.metaOptions.values.where((meta) => meta == kind).length ==
            1,
        hit: (question) => question.metaOptions[question.key] == kind,
        chance: 0.25,
      );
      final wordings = <String, int>{};
      for (final question in input.questions) {
        for (final answer in question.question.answers) {
          if (question.metaOptions[answer.option] == kind) {
            final wording = foldText(answer.text).replaceAll('.', '').trim();
            wordings[wording] = (wordings[wording] ?? 0) + 1;
          }
        }
      }
      final commonWordings = wordings.entries.toList()
        ..sort((a, b) => b.value - a.value);
      blocks.addAll([
        ReportText('### $title'),
        ProportionTable(rows),
        if (commonWordings.isNotEmpty)
          ReportText(
            'Most common wordings: ${commonWordings.take(5).map((entry) => '"${entry.key}" (${entry.value})').join(', ')}.',
          ),
      ]);
    }

    final withAny = input.questions.where((question) => question.hasMetaOption);
    final metaKey = withAny.where(
      (question) => question.metaOptions.containsKey(question.key),
    );
    blocks.add(
      ReportText(
        '${withAny.length} questions have a meta option; in ${metaKey.length} '
        'of them a meta option is the key.',
      ),
    );

    return ReportSection(
      id: 'meta_options',
      title: 'Answers about the other answers',
      question:
          'When "Todas son correctas", "Ninguna es correcta" or "A y B son '
          'correctas" is an answer, is it the key more often than chance?',
      checkedBy: CheckedBy.script,
      blocks: blocks,
    );
  }
}
