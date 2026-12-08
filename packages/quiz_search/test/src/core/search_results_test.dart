import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/quiz_search.dart';

void main() {
  test('keeps its hits in order, and they cannot change', () {
    final hits = ['b', 'a'];
    final results = SearchResults(hits: hits, hasMore: true);

    hits.add('c');

    expect(results.hits, ['b', 'a']);
    expect(results.hasMore, isTrue);
    expect(() => results.hits.add('d'), throwsUnsupportedError);
  });

  test('an empty page has no hits and nothing more', () {
    const results = SearchResults<String>.empty();

    expect(results.hits, isEmpty);
    expect(results.hasMore, isFalse);
    expect(results, SearchResults<String>(hits: const [], hasMore: false));
  });

  test('question results are search results of question hits', () {
    expect(
      const QuestionSearchResults.empty(),
      isA<SearchResults<QuestionSearchHit>>(),
    );
  });
}
