import '../analyzed_question.dart';
import '../report/report.dart';
import 'question_analysis.dart';

/// Is the longest (or shortest) answer more often the key? Tips 1 and 2.
///
/// Counts words, and leaves out questions with a meta option ("Todas son
/// correctas"), whose length says nothing, and those where two answers tie.
final class AnswerLengthAnalysis implements QuestionAnalysis {
  const AnswerLengthAnalysis({required this.shortest});

  final bool shortest;

  /// How much longer (or shorter) than the runner-up the answer must be to
  /// count as standing out.
  static const clearMargin = 0.3;

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final word = shortest ? 'shortest' : 'longest';
    final candidates = input.questions.where(
      (question) =>
          !question.hasMetaOption &&
          question.extremeOption(shortest: shortest) != null,
    );
    bool isKey(AnalyzedQuestion question) =>
        question.extremeOption(shortest: shortest)!.option == question.key;

    return ReportSection(
      id: '${word}_option',
      title: 'The $word answer',
      question: 'Is the $word answer more (or less) often the key?',
      checkedBy: CheckedBy.script,
      blocks: [
        ReportText(
          'Answers are measured in words. Questions with a meta option or a '
          'tie for $word are left out. "Clearly $word" means at least '
          '${(clearMargin * 100).round()}% ${shortest ? 'shorter' : 'longer'} '
          'than the next one.',
        ),
        ProportionTable([
          ...rowsByPolarity(
            candidates,
            qualifies: (_) => true,
            hit: isKey,
            chance: 0.25,
          ),
          ...rowsByPolarity(
            candidates,
            qualifies: (question) =>
                question.extremeOption(shortest: shortest)!.margin >=
                clearMargin,
            hit: isKey,
            chance: 0.25,
          ).map(
            (row) =>
                ProportionRow('Clearly $word: ${row.label}', row.proportion),
          ),
        ]),
      ],
    );
  }
}
