import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import '../analyzed_question.dart';
import '../classification/word_markers.dart';
import '../report/report.dart';
import '../text/spanish_text.dart';
import 'question_analysis.dart';

/// When two answers differ by a word or two, is one of them the key? Tip 9.
final class NearDuplicateAnswersAnalysis implements QuestionAnalysis {
  const NearDuplicateAnswersAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final pairs = <AnalyzedQuestion, (QuestionOption, QuestionOption)>{};
    for (final question in input.questions) {
      if (question.hasMetaOption) {
        continue;
      }
      final answers = question.question.answers;
      final found = [
        for (var i = 0; i < answers.length; i++)
          for (var j = i + 1; j < answers.length; j++)
            if (areNearDuplicates(answers[i].text, answers[j].text))
              (answers[i].option, answers[j].option),
      ];
      if (found.length == 1) {
        pairs[question] = found.single;
      }
    }
    bool inPair(AnalyzedQuestion question) {
      final (first, second) = pairs[question]!;
      return question.key == first || question.key == second;
    }

    return ReportSection(
      id: 'near_duplicate_answers',
      title: 'Two nearly identical answers',
      question:
          'When exactly two answers differ by one or two words, is one of '
          'them the key?',
      checkedBy: CheckedBy.script,
      blocks: [
        const ReportText(
          'Only questions without a meta option and with exactly one such '
          'pair. Chance is 50%: the pair is two of four answers.',
        ),
        ProportionTable(
          rowsByPolarity(
            pairs.keys,
            qualifies: (_) => true,
            hit: inPair,
            chance: 0.5,
          ),
        ),
      ],
    );
  }
}

/// Does the key repeat more words of the question than the other answers?
/// Tip 10.
final class PromptOverlapAnalysis implements QuestionAnalysis {
  const PromptOverlapAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    // The answer sharing the most (or fewest) content words with the prompt,
    // or null on a tie.
    QuestionOption? extreme(AnalyzedQuestion question, {required bool most}) {
      final promptWords = contentWordsOf(question.question.prompt);
      final scores = {
        for (final answer in question.question.answers)
          answer.option: contentWordsOf(answer.text)
              .where(promptWords.contains)
              .length,
      };
      final sorted = scores.entries.toList()
        ..sort((a, b) => most ? b.value - a.value : a.value - b.value);
      return sorted[0].value == sorted[1].value ? null : sorted[0].key;
    }

    final questions = input.questions.where((q) => !q.hasMetaOption);
    return ReportSection(
      id: 'prompt_overlap',
      title: 'Answers that repeat words of the question',
      question:
          'Is the answer that repeats the most words of the question more '
          'often the key? And the one that repeats the fewest, less often?',
      checkedBy: CheckedBy.script,
      blocks: [
        const ReportText(
          'Words of at least three letters that are not common Spanish '
          'words, compared without accents or case. Ties are left out.',
        ),
        ProportionTable([
          ...rowsByPolarity(
            questions,
            qualifies: (question) => extreme(question, most: true) != null,
            hit: (question) => extreme(question, most: true) == question.key,
            chance: 0.25,
          ).map(
            (row) =>
                ProportionRow('Repeats the most: ${row.label}', row.proportion),
          ),
          ...rowsByPolarity(
            questions,
            qualifies: (question) => extreme(question, most: false) != null,
            hit: (question) => extreme(question, most: false) == question.key,
            chance: 0.25,
          ).map(
            (row) => ProportionRow(
              'Repeats the fewest: ${row.label}',
              row.proportion,
            ),
          ),
        ]),
      ],
    );
  }
}
