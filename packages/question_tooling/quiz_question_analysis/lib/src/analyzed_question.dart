import 'package:quiz_question_compiler/quiz_question_compiler.dart';

import 'classification/meta_option.dart';
import 'classification/question_polarity.dart';
import 'text/spanish_text.dart';

/// A question with what the analyses need to know about it, worked out once.
final class AnalyzedQuestion {
  factory AnalyzedQuestion(
    Question question, {
    required PolarityLabels polarityLabels,
  }) {
    final evidence = polarityEvidenceOf(question.prompt);
    final label = polarityLabels.labelOf(question.code);
    return AnalyzedQuestion._(
      question: question,
      polarityEvidence: evidence,
      polarity:
          label ??
          (evidence == PolarityEvidence.negative
              ? QuestionPolarity.negative
              : QuestionPolarity.positive),
      polarityReviewed: label != null,
      metaOptions: {
        for (final answer in question.answers)
          answer.option: ?metaOptionOf(answer.text),
      },
      wordCounts: {
        for (final answer in question.answers)
          answer.option: wordsOf(answer.text).length,
      },
    );
  }

  AnalyzedQuestion._({
    required this.question,
    required this.polarityEvidence,
    required this.polarity,
    required this.polarityReviewed,
    required this.metaOptions,
    required this.wordCounts,
  });

  final Question question;

  /// What the prompt's wording alone says.
  final PolarityEvidence polarityEvidence;

  /// The reviewed label when there is one, else what the wording says, taking
  /// [PolarityEvidence.uncertain] as positive.
  final QuestionPolarity polarity;

  /// Whether [polarity] comes from the reviewed labels.
  final bool polarityReviewed;

  /// The answers that talk about the others, like "Todas son correctas".
  final Map<QuestionOption, MetaOption> metaOptions;

  /// The number of words of each answer.
  final Map<QuestionOption, int> wordCounts;

  bool get hasMetaOption => metaOptions.isNotEmpty;

  /// Whether someone should read the prompt to settle its polarity.
  bool get needsPolarityReview =>
      !polarityReviewed && polarityEvidence != PolarityEvidence.positive;

  QuestionOption get key => question.correctOption;

  /// The option with the most (or, with [shortest], the fewest) words, or
  /// null when two share that count.
  ({QuestionOption option, double margin})? extremeOption({
    bool shortest = false,
  }) {
    final sorted = wordCounts.entries.toList()
      ..sort((a, b) => shortest ? a.value - b.value : b.value - a.value);
    final first = sorted[0];
    final second = sorted[1];
    if (first.value == second.value) {
      return null;
    }
    // How much longer (or shorter) than the runner-up, as a fraction of it.
    final margin = shortest
        ? (second.value - first.value) / second.value
        : (first.value - second.value) / second.value;
    return (option: first.key, margin: margin);
  }
}

/// Polarities that someone (a person or an LLM) has read and settled, for
/// prompts whose wording leaves them in doubt.
///
/// The file has one question per line, its code and its polarity:
///
/// ```text
/// # Comments start with #.
/// 1A01004 negative
/// 1A01007 positive
/// ```
final class PolarityLabels {
  const PolarityLabels(this._labels);

  /// Throws a [FormatException] for a malformed line or a repeated code.
  factory PolarityLabels.parse(String source) {
    final labels = <String, QuestionPolarity>{};
    for (final line in readContentLines(source)) {
      final parts = line.split(RegExp(r'\s+'));
      final polarity = parts.length == 2
          ? QuestionPolarity.values.asNameMap()[parts[1]]
          : null;
      if (polarity == null) {
        throw FormatException(
          'Expected "<code> positive" or "<code> negative", got: $line',
        );
      }
      if (labels.containsKey(parts[0])) {
        throw FormatException('Repeated polarity label for ${parts[0]}.');
      }
      labels[parts[0]] = polarity;
    }
    return PolarityLabels(labels);
  }

  static const empty = PolarityLabels({});

  final Map<String, QuestionPolarity> _labels;

  Iterable<String> get codes => _labels.keys;

  QuestionPolarity? labelOf(String code) => _labels[code];
}
