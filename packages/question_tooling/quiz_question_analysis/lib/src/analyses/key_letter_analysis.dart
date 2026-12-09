import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import '../analyzed_question.dart';
import '../report/report.dart';
import '../statistics/proportion.dart';
import 'question_analysis.dart';

/// In the official order, is one letter the key more often? Tip 11.
///
/// Only meaningful where answers keep that order: the real exam, and the app
/// with shuffling off or for questions that can't be shuffled.
final class KeyLetterAnalysis implements QuestionAnalysis {
  const KeyLetterAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    List<ProportionRow> rows(String label, Iterable<AnalyzedQuestion> subset) {
      final list = subset.toList();
      return [
        for (final option in QuestionOption.values)
          ProportionRow(
            '$label: ${option.code}',
            Proportion(
              hits: list.where((question) => question.key == option).length,
              total: list.length,
              chance: 0.25,
            ),
          ),
      ];
    }

    final questions = input.questions;
    return ReportSection(
      id: 'key_letter',
      title: 'The letter of the key',
      question:
          'In the official order of the answers, is one letter the key more '
          'often than the others?',
      checkedBy: CheckedBy.script,
      blocks: [
        const ReportText(
          'Never show this tip while the app shuffles answers: there, the '
          'letter means nothing.',
        ),
        ProportionTable([
          ...rows('All', questions),
          ...rows(
            'Can be shuffled',
            questions.where((question) => question.question.shuffleable),
          ),
          ...rows(
            'Fixed order',
            questions.where((question) => !question.question.shuffleable),
          ),
          ...rows(
            'No meta option',
            questions.where((question) => !question.hasMetaOption),
          ),
        ]),
      ],
    );
  }
}
