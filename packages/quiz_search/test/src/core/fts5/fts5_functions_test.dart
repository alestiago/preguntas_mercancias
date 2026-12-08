import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/src/core/fts5/fts5_functions.dart';
import 'package:quiz_search/src/core/fts5/fts5_marked.dart';
import 'package:quiz_search/src/database/search_database.dart';

void main() {
  late SearchDatabase database;

  setUp(() => database = SearchDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  group('Fts5Functions', () {
    test('names each column by its index in the table', () {
      final entries = database.glossarySearchEntries;

      expect(
        entries.highlight(entries.term),
        'highlight(glossary_search_entries, 2, char(57344), char(57345))',
      );
      expect(
        entries.snippet(entries.definition, words: 24),
        "snippet(glossary_search_entries, 4, char(57344), char(57345), '…', "
        '24)',
      );
    });

    test('bm25 weighs every column in table order, 0 when not given', () {
      final entries = database.glossarySearchEntries;

      expect(
        entries.bm25({entries.definition: 1, entries.term: 10}),
        'bm25(glossary_search_entries, 0.0, 0.0, 10.0, 0.0, 1.0)',
      );
    });

    test('rejects a column of another table', () {
      final entries = database.glossarySearchEntries;
      final questions = database.questionSearchEntries;

      expect(() => entries.highlight(questions.prompt), throwsArgumentError);
      expect(() => entries.bm25({questions.prompt: 1}), throwsArgumentError);
    });

    test('marks matches with the markers Fts5Marked reads', () async {
      final entries = database.glossarySearchEntries;
      await database.customStatement(
        'INSERT INTO glossary_search_entries VALUES '
        "('bank', 'epoc', 'EPOC', '', 'Enfermedad del pulmón')",
      );

      final row = await database
          .customSelect(
            'SELECT ${entries.highlight(entries.definition)} AS definition '
            "FROM glossary_search_entries WHERE glossary_search_entries MATCH 'pulmon'",
          )
          .getSingle();

      expect(row.readMarked('definition').matchedText?.segments, [
        (text: 'Enfermedad del ', inRange: false),
        (text: 'pulmón', inRange: true),
      ]);
    });
  });
}
