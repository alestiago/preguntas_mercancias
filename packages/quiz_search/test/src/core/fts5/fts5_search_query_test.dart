import 'package:drift/drift.dart' show QueryRow;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:quiz_search/src/core/fts5/fts5_search_query.dart';
import 'package:quiz_search/src/database/search_database.dart';

void main() {
  group('Fts5SearchQuery', () {
    test('matches the text, or nothing when it is not worth searching', () {
      expect(
        GlossarySearchQuery(text: 'Ley 16/1987').fts5Match?.expression,
        '"Ley"* "16"* "1987"*',
      );
      expect(GlossarySearchQuery(text: '  ').fts5Match, isNull);
      expect(GlossarySearchQuery(text: 'a').fts5Match, isNull);
    });

    test('asks for one row more than a page, from the offset', () {
      final query = GlossarySearchQuery(text: 'ley', limit: 20, offset: 40);

      expect([for (final v in query.pageVariables) v.value], [21, 40]);
    });

    group('pageOf', () {
      late SearchDatabase database;

      setUp(() => database = SearchDatabase(NativeDatabase.memory()));
      tearDown(() => database.close());

      List<QueryRow> rowsOf(int count) => [
        for (var i = 0; i < count; i++) QueryRow({'n': i}, database),
      ];
      int hitOf(QueryRow row) => row.read<int>('n');

      test('keeps a page of hits and says there is more', () {
        final query = GlossarySearchQuery(text: 'ley', limit: 2);

        final page = query.pageOf(rowsOf(3), hitOf);

        expect(page, SearchResults(hits: [0, 1], hasMore: true));
      });

      test('says there is no more when the rows fit in the page', () {
        final query = GlossarySearchQuery(text: 'ley', limit: 2);

        expect(
          query.pageOf(rowsOf(2), hitOf),
          SearchResults(hits: [0, 1], hasMore: false),
        );
      });
    });
  });
}
