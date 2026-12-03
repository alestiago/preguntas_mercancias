# quiz_search: agent notes

See [README.md](README.md) and
[plans/QUESTION_SEARCH_PLAN.md](../../plans/QUESTION_SEARCH_PLAN.md). Rules
agents most often get wrong:

- **Never user data here.** The index is rebuilt from the bundled questions
  and may be dropped at any time (ADR 0004). Progress, attempts and settings
  belong in `quiz_persistence`.
- **No migrations or schema dumps.** Don't add a `drift_schemas/` directory or
  list the index database in a `databases:` option: `tool/regen.sh` would
  start dumping its schema. On a schema change, drop and rebuild.
- **Changing the index**: tables in `question_search_tables.drift`, then bump
  `schemaVersion`. What a row holds in `question_search_index.dart`, then bump
  `_rowFormatVersion`. Forgetting either leaves old rows in installed apps.
- **Generated code**: `question_search_database.g.dart` comes from
  `tool/regen.sh`. Never edit it by hand.
- **Open the database with `openDatabaseFile()`** from
  `package:quiz_persistence/database_file.dart`, never with `driftDatabase()`
  directly, so the web runtime stays shared.
- **Never pass typed text to `MATCH` as is.** FTS5 treats `"`, `-`, `:`, `*`,
  `(` and `NEAR` as operators. Build the query with the query builder.
- **Hits name questions by code.** The app gets the `Question` from
  `QuestionCatalog.byCode`. Don't copy question text into results beyond the
  highlighted snippets.
- **Public API**: `lib/quiz_search.dart` exports the contract, its models and
  the Drift implementation, never the database or its generated code.
- **Fake**: `FakeQuestionSearch` in `quiz_app_test` keeps the same contract
  (best first, bank-scoped, empty query matches nothing). Change them together.

Check: `fvm exec ../../tool/verify.sh --only quiz_search` (flutter analyze --no-pub, flutter test --no-pub).
