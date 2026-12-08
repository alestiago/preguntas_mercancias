import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/quiz_search.dart';

/// Every query, built with the same text and page, so the rules of
/// [SearchQuery] are checked once for all of them.
final _queries = <String, SearchQuery Function({int limit, int offset})>{
  'QuestionSearchQuery': ({limit = SearchQuery.defaultLimit, offset = 0}) =>
      QuestionSearchQuery(text: 'epoc', limit: limit, offset: offset),
  'GlossarySearchQuery': ({limit = SearchQuery.defaultLimit, offset = 0}) =>
      GlossarySearchQuery(text: 'epoc', limit: limit, offset: offset),
};

void main() {
  for (final MapEntry(key: name, value: build) in _queries.entries) {
    group(name, () {
      test('starts at the first page', () {
        final query = build();

        expect(query.limit, SearchQuery.defaultLimit);
        expect(query.offset, 0);
      });

      test('the next page is the same kind of query, one page further', () {
        final next = build(limit: 20, offset: 40).nextPage();

        expect(next.runtimeType, build().runtimeType);
        expect(next, build(limit: 20, offset: 60));
      });

      test('rejects a limit out of range and a negative offset', () {
        expect(() => build(limit: 0), throwsRangeError);
        expect(() => build(limit: SearchQuery.maxLimit + 1), throwsRangeError);
        expect(() => build(offset: -1), throwsRangeError);
      });
    });
  }

  test('queries of different searches are never equal', () {
    expect(
      QuestionSearchQuery(text: 'epoc'),
      isNot(GlossarySearchQuery(text: 'epoc')),
    );
  });
}
