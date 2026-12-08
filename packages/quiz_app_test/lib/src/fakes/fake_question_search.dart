import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

/// An in-memory [QuestionSearch] with the same contract as
/// `DriftQuestionSearch`: case and accents ignored, every word must start a
/// word of the code, prompt, answers or reference, one-character searches
/// match nothing, and the reference is shown only when it matched.
///
/// Hits come in catalog order instead of by relevance.
class FakeQuestionSearch implements QuestionSearch {
  FakeQuestionSearch({this.indexError, this.searchError});

  /// A search that is closed when the current test ends.
  factory FakeQuestionSearch.closedAfterTest() {
    final search = FakeQuestionSearch();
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
  final queries = <QuestionSearchQuery>[];

  QuestionCatalog? _catalog;

  @override
  Future<void> ensureIndexed(QuestionCatalog catalog) async {
    ensureIndexedCallCount += 1;
    final error = indexError;
    if (error != null) {
      throw error;
    }
    _catalog = catalog;
  }

  @override
  Future<QuestionSearchResults> search(QuestionSearchQuery query) async {
    queries.add(query);
    final error = searchError;
    if (error != null) {
      throw error;
    }

    final words = _wordsOf(_fold(query.text));
    final matches = _matches(query, words);
    final page = matches.skip(query.offset).take(query.limit + 1).toList();

    return QuestionSearchResults(
      hits: [
        for (final question in page.take(query.limit))
          QuestionSearchHit(
            questionCode: question.code,
            prompt: _highlight(question.prompt, words),
            reference: switch (question.reference) {
              final reference?
                  when _highlight(reference, words).ranges.isNotEmpty =>
                _highlight(reference, words),
              _ => null,
            },
          ),
      ],
      hasMore: page.length > query.limit,
    );
  }

  @override
  Future<List<String>> findAllCodes(QuestionSearchQuery query) async {
    queries.add(query);
    final error = searchError;
    if (error != null) {
      throw error;
    }
    return [
      for (final question in _matches(query, _wordsOf(_fold(query.text))))
        question.code,
    ];
  }

  List<Question> _matches(QuestionSearchQuery query, List<String> words) {
    final catalog = _catalog;
    if (catalog == null || words.every((word) => word.length < 2)) {
      return const [];
    }
    return [
      for (final question in catalog.questions)
        if ((query.sections.isEmpty ||
                query.sections.contains(question.section)) &&
            words.every(
              (word) => _fieldsOf(question).any(
                (field) =>
                    _wordsOf(_fold(field))
                        .any((fieldWord) => fieldWord.startsWith(word)),
              ),
            ))
          question,
    ];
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

List<String> _fieldsOf(Question question) => [
  question.code,
  question.prompt,
  for (final answer in question.answers) answer.text,
  ?question.reference,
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
