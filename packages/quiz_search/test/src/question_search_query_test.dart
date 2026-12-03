import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/quiz_search.dart';

void main() {
  group('QuestionSearchQuery', () {
    test('is empty when the text is only whitespace', () {
      expect(QuestionSearchQuery(text: '').isEmpty, isTrue);
      expect(QuestionSearchQuery(text: '  \n').isEmpty, isTrue);
      expect(QuestionSearchQuery(text: ' ley ').isEmpty, isFalse);
    });

    test('searches every section and starts at the first page by default', () {
      final query = QuestionSearchQuery(text: 'ley');

      expect(query.sections, isEmpty);
      expect(query.limit, QuestionSearchQuery.defaultLimit);
      expect(query.offset, 0);
    });

    test('the next page keeps the search and skips this page', () {
      final query = QuestionSearchQuery(
        text: 'ley',
        sections: {'1A'},
        limit: 20,
        offset: 40,
      );

      expect(
        query.nextPage(),
        QuestionSearchQuery(
          text: 'ley',
          sections: {'1A'},
          limit: 20,
          offset: 60,
        ),
      );
    });

    test('does not change when the given sections do', () {
      final sections = {'1A'};
      final query = QuestionSearchQuery(text: 'ley', sections: sections);

      sections.add('1B');

      expect(query.sections, {'1A'});
      expect(() => query.sections.add('1C'), throwsUnsupportedError);
    });

    test('rejects a limit out of range and a negative offset', () {
      expect(
        () => QuestionSearchQuery(text: 'ley', limit: 0),
        throwsRangeError,
      );
      expect(
        () => QuestionSearchQuery(
          text: 'ley',
          limit: QuestionSearchQuery.maxLimit + 1,
        ),
        throwsRangeError,
      );
      expect(
        () => QuestionSearchQuery(text: 'ley', offset: -1),
        throwsRangeError,
      );
    });
  });
}
