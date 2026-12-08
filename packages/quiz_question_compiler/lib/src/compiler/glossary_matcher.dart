import 'package:quiz_questions/question_ingestion.dart';

import '../parsers/glossary_text_parser.dart';

/// Finds the glossary terms in a text of a question.
///
/// Only the compiler uses it, so what is reviewed in the diff of the compiled
/// questions is exactly what the apps show. The rules:
///
/// - Forms match whole words: "ERC" doesn't match inside "ERCP".
/// - Acronyms (forms written in capitals) match exactly. Other forms ignore
///   case but keep accents. Runs of whitespace count as one space.
/// - At each word, the longest form wins, and matches never overlap.
/// - Only the first appearance of each term in a text counts.
final class GlossaryMatcher {
  /// Throws a [FormatException] if a form doesn't start and end with a letter
  /// or digit, or if one form belongs to several terms.
  factory GlossaryMatcher(Iterable<GlossaryEntry> entries) {
    final formsByKey = <String, List<_Form>>{};
    var maxWords = 0;
    for (final entry in entries) {
      for (final form in entry.forms) {
        final normalized = _normalize(form);
        final words = _wordPattern.allMatches(normalized).toList();
        if (words.isEmpty ||
            words.first.start != 0 ||
            words.last.end != normalized.length) {
          throw FormatException(
            'Glossary form "$form" of ${entry.term.id} must start and end '
            'with a letter or digit.',
          );
        }
        final key = normalized.toLowerCase();
        final forms = formsByKey.putIfAbsent(key, () => []);
        final other = forms.where((item) => item.termId != entry.term.id);
        if (other.isNotEmpty) {
          throw FormatException(
            'Glossary form "$form" belongs to ${other.first.termId} and to '
            '${entry.term.id}.',
          );
        }
        forms.add(
          _Form(
            termId: entry.term.id,
            normalized: normalized,
            isAcronym: form == form.toUpperCase() && form != form.toLowerCase(),
          ),
        );
        if (words.length > maxWords) {
          maxWords = words.length;
        }
      }
    }
    return GlossaryMatcher._(formsByKey, maxWords);
  }

  GlossaryMatcher._(this._formsByKey, this._maxWords);

  final Map<String, List<_Form>> _formsByKey;

  /// The most words in one form: no match can be longer.
  final int _maxWords;

  /// The terms in [text], in order.
  List<QuestionTerm> termsIn(String text) {
    final words = _wordPattern.allMatches(text).toList();
    final terms = <QuestionTerm>[];
    final seen = <String>{};

    var index = 0;
    while (index < words.length) {
      final match = _longestMatchAt(text, words, index);
      if (match == null) {
        index++;
        continue;
      }
      final (:termId, :wordCount) = match;
      if (seen.add(termId)) {
        terms.add(
          QuestionTerm(
            termId: termId,
            start: words[index].start,
            end: words[index + wordCount - 1].end,
          ),
        );
      }
      index += wordCount;
    }
    return List.unmodifiable(terms);
  }

  ({String termId, int wordCount})? _longestMatchAt(
    String text,
    List<RegExpMatch> words,
    int index,
  ) {
    final available = words.length - index;
    for (
      var wordCount = available < _maxWords ? available : _maxWords;
      wordCount > 0;
      wordCount--
    ) {
      final candidate = _normalize(
        text.substring(words[index].start, words[index + wordCount - 1].end),
      );
      final forms = _formsByKey[candidate.toLowerCase()] ?? const [];
      for (final form in forms) {
        if (!form.isAcronym || form.normalized == candidate) {
          return (termId: form.termId, wordCount: wordCount);
        }
      }
    }
    return null;
  }
}

final class _Form {
  const _Form({
    required this.termId,
    required this.normalized,
    required this.isAcronym,
  });

  final String termId;
  final String normalized;
  final bool isAcronym;
}

final _wordPattern = RegExp(r'[\p{L}\p{N}]+', unicode: true);
final _whitespacePattern = RegExp(r'\s+');

String _normalize(String text) => text.replaceAll(_whitespacePattern, ' ');
