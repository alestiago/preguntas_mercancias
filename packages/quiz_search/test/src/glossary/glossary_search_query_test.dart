import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/quiz_search.dart';

void main() {
  test('is empty when the text is only whitespace', () {
    expect(GlossarySearchQuery(text: '').isEmpty, isTrue);
    expect(GlossarySearchQuery(text: ' \n').isEmpty, isTrue);
    expect(GlossarySearchQuery(text: ' epoc ').isEmpty, isFalse);
  });

  test('starts at the first page by default', () {
    final query = GlossarySearchQuery(text: 'epoc');

    expect(query.limit, SearchQuery.defaultLimit);
    expect(query.offset, 0);
  });

  test('the next page keeps the text and skips this page', () {
    final query = GlossarySearchQuery(text: 'epoc', limit: 20, offset: 40);

    expect(
      query.nextPage(),
      GlossarySearchQuery(text: 'epoc', limit: 20, offset: 60),
    );
  });

  test('rejects a limit out of range and a negative offset', () {
    expect(() => GlossarySearchQuery(text: 'epoc', limit: 0), throwsRangeError);
    expect(
      () => GlossarySearchQuery(text: 'epoc', limit: SearchQuery.maxLimit + 1),
      throwsRangeError,
    );
    expect(
      () => GlossarySearchQuery(text: 'epoc', offset: -1),
      throwsRangeError,
    );
  });
}
