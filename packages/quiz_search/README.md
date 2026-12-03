# quiz_search

Question search for every quiz app: find a question by its code, prompt,
answers or legal reference. The design is in
[plans/QUESTION_SEARCH_PLAN.md](../../plans/QUESTION_SEARCH_PLAN.md).

## What it holds

| Piece | Status |
| --- | --- |
| `QuestionSearch`: the contract `quiz_app` depends on | Done (S01) |
| `QuestionSearchQuery`, `QuestionSearchResults`, `QuestionSearchHit`, `HighlightedText` | Done (S01) |
| `QuestionSearchDatabase`: an SQLite FTS5 index in its own Drift database, dropped and recreated on any schema change | Done (S02) |
| `QuestionSearchIndex`: rebuilds one bank's rows when the catalog's fingerprint changes | Done (S02) |
| `DriftQuestionSearch`: turns typed text into a safe FTS5 query (`fts5QueryFor`), ranks by BM25 and marks the matches | Done (S03) |

The fake for tests, `FakeQuestionSearch`, lives in `quiz_app_test` with the
other fakes.

## A disposable index, not user data

The index is derived entirely from the bundled question assets. It can be
dropped and rebuilt at any time, so it follows the exception in
[ADR 0004](../../docs/decisions/0004-persistence-versioning.md): its own
database file, no migrations, no schema dumps, and a rebuild on any schema
change. That is why it lives here and not in `quiz_persistence`, which holds
the user's data and must never lose it.

The index database opens its file with `openDatabaseFile()` from
`package:quiz_persistence/database_file.dart`, so it shares the web runtime
(`sqlite3.wasm`, `drift_worker.js`) with the user's database.

## Keeping the index fresh

`QuestionSearchIndex.ensureIndexed(catalog)` hashes what the index would store
for the catalog (code, section, prompt, answers and reference, in order) and
compares it with the fingerprint saved for the bank. Only when they differ does
it replace the bank's rows, in one transaction. Questions corrected without a
new edition label are picked up too.

When you change what a row holds, bump `_rowFormatVersion` in
`question_search_index.dart`. When you change the tables, bump
`schemaVersion` in `question_search_database.dart`. There is no migration to
write: the database drops every table and the index is rebuilt.

## Generated code

`lib/src/database/question_search_database.g.dart` comes from
`question_search_tables.drift` and `question_search_database.dart`. Run
`fvm exec ../../tool/regen.sh packages/quiz_search` after changing either.

## Test and analyze

```sh
fvm flutter analyze --no-pub
fvm flutter test --no-pub --test-randomize-ordering-seed=random
```

Run `fvm exec ./tool/verify.sh` from the repository root before submitting a
change.
