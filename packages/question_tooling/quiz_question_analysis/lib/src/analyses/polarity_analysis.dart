import '../classification/question_polarity.dart';
import '../report/report.dart';
import '../report/markdown_report.dart';
import 'question_analysis.dart';

/// How many questions ask for the false statement? Tip 3, and the split the
/// other analyses use.
final class PolarityAnalysis implements QuestionAnalysis {
  const PolarityAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final questions = input.questions;
    final negative = questions
        .where((question) => question.polarity == QuestionPolarity.negative)
        .length;
    final reviewed = questions.where((question) => question.polarityReviewed);
    final pending = questions.where((question) => question.needsPolarityReview);
    int evidence(PolarityEvidence value) => questions
        .where((question) => question.polarityEvidence == value)
        .length;

    return ReportSection(
      id: 'polarity',
      title: 'Questions that ask for the false statement',
      question:
          'How many questions ask for the false statement or the exception, '
          'which a hurried reader answers the wrong way round?',
      checkedBy: CheckedBy.scriptAndLlm,
      blocks: [
        ReportText(
          '**$negative of ${questions.length} questions '
          '(${percent(negative / questions.length)}) ask for the false '
          'statement or the exception.**',
        ),
        CountTable(
          headers: ['Wording of the prompt', 'Questions'],
          rows: [
            [
              'Clearly negative ("señale la incorrecta")',
              '${evidence(PolarityEvidence.negative)}',
            ],
            [
              'Has a negation that may not be the question\'s',
              '${evidence(PolarityEvidence.uncertain)}',
            ],
            ['No negation', '${evidence(PolarityEvidence.positive)}'],
            ['Settled by a reviewed label', '${reviewed.length}'],
            ['Still to review', '${pending.length}'],
          ],
        ),
        if (pending.isNotEmpty)
          ReportText(
            'Questions still to review take the polarity their wording '
            'suggests. List them with `dart run tools/analyze_questions.dart '
            '--polarity-candidates` and add their labels to the polarity '
            'file.',
          ),
      ],
    );
  }
}
