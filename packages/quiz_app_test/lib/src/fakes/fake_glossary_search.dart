import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

/// An in-memory [GlossarySearch] with the same contract as
/// `DriftGlossarySearch`: case and accents ignored, every word must start a
/// word of the term, an alias or the definition, one-character searches match
/// nothing, and a hit names the alias that matched.
///
/// Hits rank a match in the term first, then in an alias, then in the
/// definition, each group in glossary order.
class FakeGlossarySearch implements GlossarySearch {
  FakeGlossarySearch({this.indexError, this.searchError});

  /// A search that is closed when the current test ends.
  factory FakeGlossarySearch.closedAfterTest() {
    final search = FakeGlossarySearch();
    addTearDown(search.close);
    return search;
  }

  /// When set, [ensureIndexed] throws it.
  Object? indexError;

  /// When set, [search] throws it.
  Object? searchError;

  int ensureIndexedCallCount = 0;
  int closeCallCount = 0;

  /// Every query searched, oldest first.
  final queries = <GlossarySearchQuery>[];

  Glossary _glossary = Glossary.empty;

  @override
  Future<void> ensureIndexed(Glossary glossary) async {
    ensureIndexedCallCount += 1;
    final error = indexError;
    if (error != null) {
      throw error;
    }
    _glossary = glossary;
  }

  @override
  Future<SearchResults<GlossarySearchHit>> search(
    GlossarySearchQuery query,
  ) async {
    queries.add(query);
    final error = searchError;
    if (error != null) {
      throw error;
    }

    final words = _wordsOf(_fold(query.text));
    if (words.every((word) => word.length < 2)) {
      return const SearchResults.empty();
    }
    bool hasWord(String field, String word) =>
        _wordsOf(_fold(field)).any((fieldWord) => fieldWord.startsWith(word));
    bool hasAnyWord(String field) => words.any((word) => hasWord(field, word));

    final ranked = <(int, GlossaryTerm)>[];
    for (final term in _glossary.terms) {
      final fields = [term.term, ...term.aliases, term.definition];
      if (!words.every((word) => fields.any((field) => hasWord(field, word)))) {
        continue;
      }
      final rank = hasAnyWord(term.term)
          ? 0
          : term.aliases.any(hasAnyWord)
          ? 1
          : 2;
      ranked.add((rank, term));
    }
    final sorted = [
      for (final rank in [0, 1, 2])
        for (final (termRank, term) in ranked)
          if (termRank == rank) term,
    ];
    final page = sorted.skip(query.offset).take(query.limit + 1).toList();

    return SearchResults(
      hits: [
        for (final term in page.take(query.limit))
          GlossarySearchHit(
            termId: term.id,
            term: _highlight(term.term, words),
            definition: _highlight(term.definition, words),
            alias: [
              for (final alias in term.aliases)
                if (_highlight(alias, words).ranges.isNotEmpty)
                  _highlight(alias, words),
            ].firstOrNull,
          ),
      ],
      hasMore: page.length > query.limit,
    );
  }

  @override
  Future<void> close() async {
    closeCallCount += 1;
  }
}

final _word = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);

List<String> _wordsOf(String text) => [
  for (final match in _word.allMatches(text)) match.group(0)!,
];

/// [text] in lower case and without accents, one character for one, so that
/// positions still match [text].
String _fold(String text) {
  final buffer = StringBuffer();
  for (final character in text.toLowerCase().split('')) {
    buffer.write(_unaccented[character] ?? character);
  }
  return buffer.toString();
}

const _unaccented = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ç': 'c',
};

SegmentedText _highlight(String text, List<String> words) {
  final folded = _fold(text);
  return SegmentedText(text, [
    for (final match in _word.allMatches(folded))
      if (words.any((word) => match.group(0)!.startsWith(word)))
        StringRange(match.start, match.end),
  ]);
}
