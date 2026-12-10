# quiz_search

Search for every quiz app over the content it ships with: find a question by
its code, prompt, answers or legal reference, and (soon) a glossary term by its
name, aliases or definition. The design is in
[plans/QUESTION_SEARCH_PLAN.md](../../plans/QUESTION_SEARCH_PLAN.md) and, for
the glossary, [plans/GLOSSARY_PLAN.md](../../plans/GLOSSARY_PLAN.md).

It is a data client ([ADR 0011](../../docs/decisions/0011-layers-and-repositories.md)):
the features use [`search_repository`](../repositories/search_repository/),
which owns the two indexes and makes them match the content before every
search.

## Where things are

| Folder | Holds |
| --- | --- |
| `lib/src/core/` | What every search shares: `SearchIndex`, `SearchQuery`, `SearchResults`, and the safe FTS5 query builder |
| `lib/src/database/` | The one Drift database every index lives in, and its generated code |
| `lib/src/question/` | Question search: contract, query, hits, the index that rebuilds by fingerprint, and the Drift implementation |
| `lib/src/glossary/` | Glossary search: contract, query, hits, its index and the Drift implementation |
| `lib/src/drift_search_indexes.dart` | Opens the database once for every search |

Tests mirror these folders under `test/src/`.

## What it holds

| Piece | Status |
| --- | --- |
| `SearchIndex` (`core/`): the rules every search follows (one bank, rebuilt from bundled content, best first, empty query matches nothing); `SearchQuery`, the text and page every query shares; and `SearchResults`, a page of hits | Done |
| `QuestionSearch`: the contract `quiz_app` depends on, a `SearchIndex` | Done (S01) |
| `QuestionSearchQuery`, `QuestionSearchResults` (`SearchResults` of `QuestionSearchHit`), `QuestionSearchHit` (snippets are `dart_kit`'s `SegmentedText`) | Done (S01) |
| `GlossarySearch`, `GlossarySearchQuery`, `GlossarySearchHit` (`glossary/`): the contract for searching glossary terms | Done (G09) |
| `GlossarySearchIndex`, `DriftGlossarySearch`: rebuild by fingerprint; rank term, then alias, then definition; mark the matches and the alias that matched | Done (G09); `FakeGlossarySearch` in `quiz_app_test` |
| `DriftSearchIndexes`: opens the database once and gives it to both searches | Done (G09) |
| `SearchDatabase` (formerly `QuestionSearchDatabase`): the FTS5 indexes of questions and glossary terms in one Drift database, dropped and recreated on any schema change | Done (S02; glossary tables in schema 2, G09) |
| `QuestionSearchIndex`: rebuilds one bank's rows when the catalog's fingerprint changes | Done (S02) |
| `DriftQuestionSearch`: turns typed text into a safe FTS5 query (`Fts5Match`), ranks by BM25 and marks the matches | Done (S03) |

The fake for tests, `FakeQuestionSearch`, lives in `quiz_app_test` with the
other fakes.

## A disposable index, not user data

The index is derived entirely from the bundled question assets. It can be
dropped and rebuilt at any time, so it follows the exception in
[ADR 0004](../../docs/decisions/0004-persistence-versioning.md): its own
database file, no migrations, no schema dumps, and a rebuild on any schema
change. That is why it lives here and not in `quiz_database`, which holds
the user's data and must never lose it.

The index database opens its file with `openDatabaseFile()` from
`package:quiz_database/database_file.dart`, so it shares the web runtime
(`sqlite3.wasm`, `drift_worker.js`) with the user's database.

## Keeping the index fresh

`QuestionSearchIndex.ensureIndexed(catalog)` hashes what the index would store
for the catalog (code, section, prompt, answers and reference, in order) and
compares it with the fingerprint saved for the bank. Only when they differ does
it replace the bank's rows, in one transaction. Questions corrected without a
new edition label are picked up too.

When you change what a row holds, bump `_rowFormatVersion` in
`question/question_search_index.dart` (or `glossary/glossary_search_index.dart`). When you change the tables, bump
`schemaVersion` in `search_database.dart`. There is no migration to
write: the database drops every table and the index is rebuilt.

## Generated code

`lib/src/database/search_database.g.dart` comes from
`search_tables.drift` and `search_database.dart`. Run
`fvm exec ../../tool/regen.sh packages/quiz_search` after changing either.

## Test and analyze

```sh
fvm flutter analyze --no-pub
fvm flutter test --no-pub --test-randomize-ordering-seed=random
```

Run `fvm exec ./tool/verify.sh` from the repository root before submitting a
change.
