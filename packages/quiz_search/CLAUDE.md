# quiz_search: agent notes

See [README.md](README.md) and
[plans/QUESTION_SEARCH_PLAN.md](../../plans/QUESTION_SEARCH_PLAN.md). Rules
agents most often get wrong:

- **A data client** (ADR 0011): features reach search through
  `SearchRepository` (`packages/repositories/search_repository`), which owns
  these indexes and indexes before every search. Only `quiz_app`'s `app/`
  opens them (`DriftSearchIndexes`).
- **Never user data here.** The index is rebuilt from the bundled questions
  and may be dropped at any time (ADR 0004). Progress, attempts and settings
  belong in `quiz_database`.
- **No migrations or schema dumps.** Don't add a `drift_schemas/` directory or
  list the index database in a `databases:` option: `tool/regen.sh` would
  start dumping its schema. On a schema change, drop and rebuild.
- **Changing an index**: tables in `database/search_tables.drift`, then bump
  `schemaVersion` in `search_database.dart` (it drops and rebuilds every
  index). What a row holds in `question/question_search_index.dart` or
  `glossary/glossary_search_index.dart`, then bump that file's
  `_rowFormatVersion`. Forgetting either leaves old rows in installed apps.
- **One database for every search.** Apps open `DriftSearchIndexes`, which
  opens the file once and gives each search the same `SearchDatabase` (on the
  web, Drift runs in one worker). Its searches don't close the database; it
  does.
- **Generated code**: `search_database.g.dart` comes from `tool/regen.sh`.
  Never edit it by hand.
- **Open the database with `openDatabaseFile()`** from
  `package:quiz_database/database_file.dart`, never with `driftDatabase()`
  directly, so the web runtime stays shared.
- **Never pass typed text to `MATCH` as is.** FTS5 treats `"`, `-`, `:`, `*`,
  `(` and `NEAR` as operators. Bind `query.fts5Match`
  (`core/fts5/fts5_search_query.dart`).
- **FTS5 SQL goes through `core/fts5/`**: `table.highlight(table.column)`,
  `table.snippet(…)` and `table.bm25({…})` (`Fts5Functions`) instead of column
  indexes, `row.readMarked(…)` (`Fts5Marked`) to read them, and
  `query.pageVariables` with `query.pageOf(…)` for paging. Keep these out of
  `lib/quiz_search.dart` and off `SearchQuery`, which the app and its fakes
  share.
- **Hits name questions by code.** The app gets the `Question` from
  `QuestionCatalog.byCode`. Don't copy question text into results beyond the
  highlighted snippets.
- **Public API**: `lib/quiz_search.dart` exports the contract, its models and
  the Drift implementation, never the database or its generated code.
- **Folders**: `core/` for what every search shares (`core/fts5/` for the
  FTS5 helpers), `database/` for the one Drift database, and one folder per
  search (`question/`, `glossary/`).
- **Every search is a `SearchIndex`** (`lib/src/core/`), with its rules in
  that interface's doc comment. A new search (like `GlossarySearch`) implements
  it, gets its own table, fingerprint and row-format version, and a fake that
  keeps the same rules.
- **Fakes**: `FakeQuestionSearch` and `FakeGlossarySearch` in `quiz_app_test`
  keep the same contracts (best first, bank-scoped, empty query matches
  nothing, the glossary's ranking by term, alias, definition). Change them
  together.

Check: `fvm exec ../../tool/verify.sh --only quiz_search` (flutter analyze --no-pub, flutter test --no-pub).
