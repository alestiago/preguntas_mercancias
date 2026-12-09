import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import '../classification/word_markers.dart';
import '../report/report.dart';
import '../statistics/proportion.dart';
import '../text/spanish_text.dart';
import 'question_analysis.dart';

/// Two questions that ask the same thing: their prompts share almost all their
/// words (question words included, so "¿cuándo…?" and "¿dónde…?" differ) and
/// they have at least [sharedAnswerCount] identical answers. A paraphrase with
/// other words escapes it: an LLM finds those.
final class SimilarQuestionPair {
  const SimilarQuestionPair(this.first, this.second, this.similarity);

  /// The share of words two prompts must have in common.
  static const threshold = 0.8;

  /// How many identical answers two questions must have.
  static const sharedAnswerCount = 2;

  final Question first;
  final Question second;
  final double similarity;

  bool get sameKey =>
      foldedAnswer(first.correctAnswer.text) ==
      foldedAnswer(second.correctAnswer.text);

  /// Same four answers but a different key: the prompts differ in a detail,
  /// such as a vehicle class or a period, that decides the answer (or one of
  /// the two is wrong).
  bool get differsInDetail =>
      !sameKey && answerSet(first).containsAll(answerSet(second));

  /// Every pair of similar questions in [questions].
  static List<SimilarQuestionPair> findIn(List<Question> questions) {
    final words = [
      for (final question in questions) wordsOf(question.prompt).toSet(),
    ];
    final answers = [for (final question in questions) answerSet(question)];
    // Sorted by size, a prompt only needs comparing with those of similar
    // size: a Jaccard index of t needs a size ratio of at least t.
    final order = List<int>.generate(questions.length, (index) => index)
      ..sort((a, b) => words[a].length - words[b].length);
    final pairs = <SimilarQuestionPair>[];
    for (var i = 0; i < order.length; i++) {
      final a = order[i];
      if (words[a].length < 4) {
        continue;
      }
      for (var j = i + 1; j < order.length; j++) {
        final b = order[j];
        if (words[a].length < threshold * words[b].length) {
          break;
        }
        final similarity = wordSimilarity(words[a], words[b]);
        if (similarity >= threshold &&
            answers[a].where(answers[b].contains).length >= sharedAnswerCount) {
          pairs.add(
            SimilarQuestionPair(questions[a], questions[b], similarity),
          );
        }
      }
    }
    return pairs;
  }

  /// [text] folded and without its final full stop, so "Todas son
  /// correctas." and "todas son correctas" compare equal.
  static String foldedAnswer(String text) =>
      foldText(text).replaceAll(RegExp(r'[.\s]+$'), '').trim();

  static Set<String> answerSet(Question question) => {
    for (final answer in question.answers) foldedAnswer(answer.text),
  };
}

/// Which questions are asked twice, and do their keys agree? Tip 16.
final class DuplicateQuestionsAnalysis implements QuestionAnalysis {
  const DuplicateQuestionsAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final pairs = SimilarQuestionPair.findIn(
      input.questions.map((q) => q.question).toList(),
    );
    final repeated = pairs.where((pair) => pair.sameKey).toList();
    final inDetail = pairs.where((pair) => pair.differsInDetail).toList();
    final variants = pairs.length - repeated.length - inDetail.length;

    List<List<String>> rows(List<SimilarQuestionPair> list) => [
      for (final pair in list.take(40))
        [
          '${pair.first.code} · ${pair.second.code}',
          '${(pair.similarity * 100).round()}%',
          pair.first.correctAnswer.text,
          pair.second.correctAnswer.text,
        ],
    ];
    const headers = [
      'Questions',
      'Prompt similarity',
      'Key of the first',
      'Key of the second',
    ];

    return ReportSection(
      id: 'duplicate_questions',
      title: 'Questions asked twice',
      question:
          'Which questions appear twice, so learning one answers both? And '
          'which repeat the same answers with a different key, so a detail of '
          'the prompt decides?',
      checkedBy: CheckedBy.scriptAndLlm,
      blocks: [
        ReportText(
          '${pairs.length} pairs of questions share at least '
          '${(SimilarQuestionPair.threshold * 100).round()}% of the words of '
          'their prompts and ${SimilarQuestionPair.sharedAnswerCount} '
          'identical answers: ${repeated.length} with the same key, '
          '${inDetail.length} with the same four answers but a different '
          'key, and $variants variants that swap answers (see the next '
          'section).',
        ),
        const ReportText(
          '### Same four answers, different key\n\nThe prompts differ in a '
          'detail (a vehicle class, a period, an age) that decides the answer: '
          'a trap for whoever answers from memory. If no detail differs, one '
          'of the two is wrong.',
        ),
        CountTable(headers: headers, rows: rows(inDetail)),
        const ReportText('### Same key'),
        CountTable(headers: headers, rows: rows(repeated)),
      ],
    );
  }
}

/// In a family of questions that ask the same thing, are the answers that
/// recur across the family the wrong ones? Found while checking tip 16.
///
/// Banks often ask one question several times with a different key each
/// time, reusing the distractors.
final class QuestionFamilyAnalysis implements QuestionAnalysis {
  const QuestionFamilyAnalysis();

  @override
  ReportSection analyze(BankAnalysisInput input) {
    final questions = input.questions.map((q) => q.question).toList();
    final families = _families(questions);

    var sharedHits = 0;
    var sharedTotal = 0;
    var uniqueHits = 0;
    var uniqueTotal = 0;
    var familyKeys = 0;
    for (final family in families) {
      final counts = <String, int>{};
      for (final question in family) {
        for (final answer in SimilarQuestionPair.answerSet(question)) {
          counts.update(answer, (count) => count + 1, ifAbsent: () => 1);
        }
      }
      final keys = {
        for (final question in family)
          SimilarQuestionPair.foldedAnswer(question.correctAnswer.text),
      };
      familyKeys += keys.length;
      for (final question in family) {
        for (final answer in question.answers) {
          final folded = SimilarQuestionPair.foldedAnswer(answer.text);
          final isKey = answer.option == question.correctOption;
          if (counts[folded]! > 1) {
            sharedTotal++;
            if (isKey) sharedHits++;
          } else {
            uniqueTotal++;
            if (isKey) uniqueHits++;
          }
        }
      }
    }
    final questionCount = families.fold(
      0,
      (sum, family) => sum + family.length,
    );
    final examples = families
        .take(5)
        .map((family) => family.map((question) => question.code).join(' · '));

    return ReportSection(
      id: 'question_families',
      title: 'Families: one question, several keys',
      question:
          'When the same question appears several times with different '
          'answers, is an answer that recurs across the family wrong, and '
          'one that appears only once the key?',
      checkedBy: CheckedBy.script,
      blocks: [
        ReportText(
          '${families.length} families group $questionCount questions '
          '(see the previous section for how two questions are matched). '
          'Between them they have $familyKeys different keys. Examples: '
          '${examples.join('; ')}.',
        ),
        ProportionTable(subject: 'Answers', [
          ProportionRow(
            'Recurs in another question of the family',
            Proportion(hits: sharedHits, total: sharedTotal, chance: 0.25),
          ),
          ProportionRow(
            'Appears in only one question of the family',
            Proportion(hits: uniqueHits, total: uniqueTotal, chance: 0.25),
          ),
        ]),
      ],
    );
  }

  /// Questions joined by similar pairs, directly or through others: each set
  /// of two or more, in bank order.
  static List<List<Question>> _families(List<Question> questions) {
    final parent = {
      for (final question in questions) question.code: question.code,
    };
    String root(String code) {
      var current = code;
      while (parent[current] != current) {
        current = parent[current] = parent[parent[current]]!;
      }
      return current;
    }

    for (final pair in SimilarQuestionPair.findIn(questions)) {
      parent[root(pair.first.code)] = root(pair.second.code);
    }
    final groups = <String, List<Question>>{};
    for (final question in questions) {
      groups.putIfAbsent(root(question.code), () => []).add(question);
    }
    return [
      for (final group in groups.values)
        if (group.length > 1) group,
    ];
  }
}
