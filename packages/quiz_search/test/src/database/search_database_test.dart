import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/src/database/search_database.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  group('SearchDatabase', () {
    test('creates the index tables in a new file', () async {
      final database = SearchDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      expect(
        await _tableNames(database),
        containsAll([
          'question_search_entries',
          'question_search_bank_states',
          'glossary_search_entries',
          'glossary_search_bank_states',
        ]),
      );
    });

    for (final (change, versionBefore) in [('upgrade', 1), ('downgrade', 3)]) {
      test('drops every table on a schema $change and starts empty', () async {
        final database = _DatabaseAtVersion(
          NativeDatabase.memory(
            setup: (raw) {
              _createTablesOfAnotherVersion(raw);
              raw.userVersion = versionBefore;
            },
          ),
          schemaVersion: 2,
        );
        addTearDown(database.close);

        final tables = await _tableNames(database);
        expect(tables, isNot(contains('old_search_entries')));
        expect(tables, isNot(contains('old_bank_states')));
        expect(
          tables,
          containsAll([
            'question_search_entries',
            'question_search_bank_states',
            'glossary_search_entries',
            'glossary_search_bank_states',
          ]),
        );
        expect(
          await database.select(database.questionSearchEntries).get(),
          isEmpty,
        );
        expect(
          await database.select(database.questionSearchBankStates).get(),
          isEmpty,
        );
      });
    }
  });
}

final class _DatabaseAtVersion extends SearchDatabase {
  _DatabaseAtVersion(super.executor, {required this.schemaVersion});

  @override
  final int schemaVersion;
}

/// Tables as another version of the app could have left them: the current
/// ones with rows, and some this version doesn't know.
void _createTablesOfAnotherVersion(sqlite3.Database raw) {
  raw
    ..execute(
      'CREATE VIRTUAL TABLE question_search_entries USING fts5('
      'bank_id UNINDEXED, code, section UNINDEXED, prompt, answers, reference)',
    )
    ..execute(
      'CREATE TABLE question_search_bank_states ('
      'bank_id TEXT NOT NULL PRIMARY KEY, fingerprint TEXT NOT NULL)',
    )
    ..execute(
      "INSERT INTO question_search_entries VALUES ('bank', '1A01', '1A', "
      "'Enunciado', 'Respuestas', 'Ley')",
    )
    ..execute(
      "INSERT INTO question_search_bank_states VALUES ('bank', 'stale')",
    )
    ..execute('CREATE VIRTUAL TABLE old_search_entries USING fts5(text)')
    ..execute('CREATE TABLE old_bank_states (bank_id TEXT)');
}

Future<List<String>> _tableNames(GeneratedDatabase database) async {
  final rows = await database
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%'",
      )
      .get();
  return [for (final row in rows) row.read<String>('name')];
}
