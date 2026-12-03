import 'package:drift/drift.dart';
import 'package:quiz_persistence/database_file.dart';

part 'question_search_database.g.dart';

/// The search index: an FTS5 table of every bank's questions.
///
/// Everything in it is derived from the bundled questions, so a schema change
/// drops every table and starts empty, and the index is rebuilt on its next
/// use (ADR 0004). Never store user data here.
///
/// Not final, so tests can open it at another schema version.
@DriftDatabase(include: {'question_search_tables.drift'})
class QuestionSearchDatabase extends _$QuestionSearchDatabase {
  QuestionSearchDatabase(super.executor);

  /// Opens the database file called [name].
  ///
  /// Unlike the user's database, renaming it loses nothing: the new file is
  /// rebuilt. Apps that share a web origin still need different names.
  QuestionSearchDatabase.named(String name) : super(openDatabaseFile(name));

  /// Bump it whenever the tables change. There is no migration to write.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      // Drift calls this on downgrades too, such as after installing an older
      // version of the app.
      onUpgrade: (migrator, from, to) async {
        await _dropAllTables();
        await migrator.createAll();
      },
    );
  }

  /// Drops every table, including ones a later or earlier version created.
  Future<void> _dropAllTables() async {
    // Dropping a virtual table drops its shadow tables, so they go first.
    for (final name in await _tableNames(
      "AND sql LIKE 'CREATE VIRTUAL TABLE%'",
    )) {
      await customStatement('DROP TABLE IF EXISTS "$name"');
    }
    for (final name in await _tableNames("AND name NOT LIKE 'sqlite_%'")) {
      await customStatement('DROP TABLE IF EXISTS "$name"');
    }
  }

  Future<List<String>> _tableNames(String condition) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' $condition",
    ).get();
    return [for (final row in rows) row.read<String>('name')];
  }
}
