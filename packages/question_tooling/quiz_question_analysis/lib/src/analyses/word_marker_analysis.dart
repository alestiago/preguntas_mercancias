import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import '../analyzed_question.dart';
import '../classification/question_polarity.dart';
import '../classification/word_markers.dart';
import '../report/markdown_report.dart';
import '../report/report.dart';
import '../statistics/proportion.dart';
import 'question_analysis.dart';

/// Are answers with absolute words ("siempre", "nunca", "solo") rarely the
/// key, and those with softening words ("puede", "salvo") often? Tips 6 and 7.
///
/// Counts answers, in questions without a meta option, where each answer is
/// the key one time in four.
final class WordMarkerAnalysis implements QuestionAnalysis {
  const WordMarkerAnalysis(this.marker);

  final WordMarker marker;

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final questions = input.questions.where((q) => !q.hasMetaOption).toList();

    Proportion answersWithMarker(Iterable<AnalyzedQuestion> subset) {
      var hits = 0;
      var total = 0;
      for (final question in subset) {
        for (final answer in question.question.answers) {
          if (marker.matchesIn(answer.text).isNotEmpty) {
            total++;
            if (answer.option == question.key) hits++;
          }
        }
      }
      return Proportion(hits: hits, total: total, chance: 0.25);
    }

    // The cleanest comparison: one answer has the marker and three don't.
    QuestionOption? onlyMarked(AnalyzedQuestion question) {
      final marked = [
        for (final answer in question.question.answers)
          if (marker.matchesIn(answer.text).isNotEmpty) answer.option,
      ];
      return marked.length == 1 ? marked.single : null;
    }

    final perWord = <String, ({int hits, int total})>{};
    for (final question in questions) {
      for (final answer in question.question.answers) {
        for (final word in marker.matchesIn(answer.text)) {
          final current = perWord[word] ?? (hits: 0, total: 0);
          perWord[word] = (
            hits: current.hits + (answer.option == question.key ? 1 : 0),
            total: current.total + 1,
          );
        }
      }
    }
    final wordRows = perWord.entries.toList()
      ..sort((a, b) => b.value.total - a.value.total);

    return ReportSection(
      id: '${marker.id}_words',
      title: marker.title,
      question:
          'Is an answer with ${marker.title.toLowerCase()} '
          '(${marker.words.take(6).join(', ')}…) the key more or less often '
          'than chance?',
      checkedBy: CheckedBy.scriptAndLlm,
      blocks: [
        const ReportText(
          'Counted over answers of questions without a meta option. A word '
          'list matches words, not meaning ("no siempre" counts as '
          '"siempre"), so read the examples before trusting a weak result.',
        ),
        ProportionTable(subject: 'Answers', [
          ProportionRow('All', answersWithMarker(questions)),
          ProportionRow(
            'Ask for the true one',
            answersWithMarker(
              questions.where((q) => q.polarity == QuestionPolarity.positive),
            ),
          ),
          ProportionRow(
            'Ask for the false one',
            answersWithMarker(
              questions.where((q) => q.polarity == QuestionPolarity.negative),
            ),
          ),
        ]),
        ProportionTable(
          rowsByPolarity(
                questions,
                qualifies: (question) => onlyMarked(question) != null,
                hit: (question) => onlyMarked(question) == question.key,
                chance: 0.25,
              )
              .map(
                (row) => ProportionRow(
                  'Only one answer has it: ${row.label}',
                  row.proportion,
                ),
              )
              .toList(),
        ),
        CountTable(
          headers: ['Word', 'Answers', 'Of them, the key', 'Rate'],
          rows: [
            for (final MapEntry(key: word, value: count) in wordRows.take(15))
              [
                word,
                '${count.total}',
                '${count.hits}',
                percent(count.hits / count.total),
              ],
          ],
        ),
      ],
    );
  }
}
