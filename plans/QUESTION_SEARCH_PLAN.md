---
status: active
updated: 2026-12-03
issue: none yet (open one per item once approved)
---

# Plan: question search with Drift and FTS5

Users want to find a question they half remember ("la del arrendatario que no
paga"), every question about one law ("Ley 16/1987"), or one question by its
code (to report a mistake). Today the only ways in are by section or by
practice mode.

This plan adds a search screen backed by an SQLite FTS5 index kept in Drift.
The index is a **derived cache** of the bundled question assets: the `.txt`
sources stay the source of truth, and the index can be thrown away and rebuilt
at any time.

## 1. Goals and non-goals

Goals:

- Search box reachable from home, with results while typing.
- Matches the question code, the prompt, the answers and the legal reference
  (`reference`, the `NORMA:` field).
- Ignores case and accents: `codigo` finds `Código`.
- Word-prefix matching: `arrend` finds `arrendatario` and `arrendamiento`.
- Results ranked by relevance (BM25), with the matching words highlighted.
- Optional filter by section.
- Tapping a result opens that question on its own, as the history already does.
- Works offline, on Android and web, and the same way in every app (ADR 0007).

Non-goals (first version):

- Moving the question bank into Drift as its source of truth. The `.txt` files
  and generated JSON stay where they are, and `QuestionCatalog` stays in
  memory for practice, history and display.
- Spanish stemming. FTS5 only ships an English stemmer (`porter`), so
  `transportista` does not find `transporte`. Prefix queries (`transport`)
  cover most of the need.
- Typo tolerance and semantic search.
- Filters by the user's progress and "practise these results". These come in
  phase 2 (§7).

## 2. What exists today

| Piece | Where | Relevance |
| --- | --- | --- |
| Question sources and compiled JSON | [`transporte_mercancias_questions_bank/assets/`](../packages/questions_bank/transporte_mercancias_questions_bank/assets/) | Source of the index. 4,475 questions (3.3 MB JSON) in mercancías, 540 in enfermero |
| Loader and in-memory catalog | [`QuestionBankLoader`](../packages/quiz_questions/lib/src/banks/question_bank_loader.dart), [`QuestionCatalog`](../packages/quiz_questions/lib/src/models/question_catalog.dart) | Feeds the index. `byCode` turns search hits back into `Question`s |
| Catalog loading and caching | [`AppDependencies`](../packages/quiz_app/lib/src/app/app_dependencies.dart) | Where the search dependency is created, built and closed |
| User-data database | [`QuizDatabase`](../packages/quiz_persistence/lib/src/database/quiz_database.dart) | Progress, attempts, exam results. Governed by ADR 0004. **The index does not go here** (§4.1) |
| Web SQLite runtime | `apps/*/web/sqlite3.wasm` | Checked on 2026-12-03: it contains FTS5 with the `unicode61`, `remove_diacritics` and `trigram` tokenizers |
| Native SQLite in `flutter test` | `sqlite3` 3.5.0 (SQLite 3.53.3) | Checked on 2026-12-03 with `NativeDatabase.memory()`: an FTS5 table with `unicode61 remove_diacritics 2`, prefix queries, `snippet()` and `bm25()` all work |
| One-question practice | `newSingleQuestionLaunch` in [`practice_launches.dart`](../packages/quiz_app/lib/src/practice/launch/practice_launches.dart) | What a tapped result opens. The history already uses it |
| Opening a database file | `openDatabaseFile()`, exported by [`package:quiz_persistence/database_file.dart`](../packages/quiz_persistence/lib/database_file.dart) | `QuestionSearchDatabase` opens its file through it, like `QuizDatabase` |
| Test dependencies | `testAppDependencies` in [`quiz_app_test`](../packages/quiz_app_test/lib/src/test_app_dependencies.dart) | Gets a `FakeQuestionSearch` default, so no test changes when the store is added |

## 3. UX

- **Entry point:** a search icon in the home app bar, next to history.
- **Search screen:** a text field with focus on open, section chips below it,
  then the result list.
- **Result row:** code and section, the prompt with matching words
  highlighted (an FTS5 `snippet()` when the prompt is long), and the matching
  reference when the match was there.
- **States:** "Preparando la búsqueda…" while the index is being built (first
  launch or new edition), a hint before typing, "Sin resultados" with the
  query, and an error with retry.
- **Tap:** opens the question on its own (`newSingleQuestionLaunch`). Back returns to
  the search with the query and scroll position kept.

The copy is shared by every app, so it goes in `app_es.arb`.

## 4. Design

### 4.1 A separate, disposable database

The index lives in its own Drift database, `QuestionSearchDatabase`, in its
own file (`<storageName>_search`) and its own package, `quiz_search`, not in
`QuizDatabase` or `quiz_persistence`.

- `QuizDatabase` holds user data, which ADR 0004 says must never be lost or
  recreated. The index holds nothing that cannot be rebuilt from the assets.
  Keeping them apart means the index can be dropped freely without weakening
  that rule.
- Index schema changes don't need migrations, schema dumps or migration
  tests. On any `schemaVersion` change, `onUpgrade` drops every table and the
  index is rebuilt.
- The cost: SQL cannot join search hits with progress tables. Phase 2 filters
  by progress in Dart, on the set of matching codes, which is cheap.

ADR 0004 already allows this kind of database (amended on 2026-12-03). S05
records this one by name.

### 4.2 Schema

Declared in a `.drift` file, with the `fts5` module enabled in
`quiz_search/build.yaml` (`sql: { options: { modules: [fts5] } }`):

```sql
CREATE VIRTUAL TABLE question_search USING fts5(
  bank_id UNINDEXED,
  code,
  section UNINDEXED,
  prompt,
  answers,
  reference,
  tokenize = 'unicode61 remove_diacritics 2'
);

CREATE TABLE search_index_state (
  bank_id TEXT NOT NULL PRIMARY KEY,
  fingerprint TEXT NOT NULL
);
```

- `answers` holds the answer texts joined with newlines.
- `unicode61` with `remove_diacritics 2` lowercases text and removes accents
  (`ñ` becomes `n`, which is acceptable for search).
- `trigram` was considered for substring matching. It was rejected: it needs at
  least three characters, roughly triples the index size, and ranks worse.
  Word-prefix matching covers how people search for these questions.

### 4.3 Keeping the index fresh

After the catalog loads, the app calls `ensureIndexed(bankId, catalog)`:

1. Compute a fingerprint of the catalog: the edition, plus a hash of every
   question's code, section, prompt, answers and reference. The hash matters
   because questions are sometimes corrected without a new edition label.
2. If `search_index_state` holds the same fingerprint for `bankId`, stop.
3. Otherwise, in one transaction, delete the bank's rows, insert every
   question in a batch, and store the new fingerprint.

Building runs in the background after home appears. Drift runs queries off the
UI thread already (a background isolate on Android, a web worker on the web).
The search screen shows "Preparando la búsqueda…" until the build finishes.

### 4.4 Queries

User input is never passed to `MATCH` as is. FTS5 query syntax treats `"`,
`-`, `:`, `*`, `(` and `NEAR` as operators, and a stray one is a syntax error.
A pure query builder:

1. Normalizes the text and splits it into tokens the way `unicode61` does, so
   `16/1987` becomes `16` and `1987`.
2. Quotes each token and adds a prefix star: `"16"* "1987"*`, which FTS5
   combines with AND.
3. Returns no query when every word has one character (prefix queries on
   single letters match too much). One-character words next to longer ones
   stay: `art 6`.

The search runs:

```sql
SELECT code,
       snippet(question_search, 3, '[', ']', '…', 24) AS prompt_snippet,
       highlight(question_search, 5, '[', ']') AS reference_highlight
FROM question_search
WHERE question_search MATCH :query
  AND bank_id = :bankId
  AND (:sections IS NULL OR section IN :sections)
ORDER BY bm25(question_search, 0, 10.0, 0, 5.0, 1.0, 3.0)
LIMIT :limit OFFSET :offset;
```

The BM25 weights rank code matches first, then prompt, reference and answers.
The real highlight markers will be private-use characters rather than brackets,
so they never clash with question text. The S03 tests settle the final weights.

### 4.5 Package boundaries

| Piece | Package | Notes |
| --- | --- | --- |
| `QuestionSearch` interface, `QuestionSearchQuery`, `QuestionSearchResults`, `QuestionSearchHit`, `HighlightedText` (now `SegmentedText` in `dart_kit`) | `quiz_search` | Done (S01). A hit carries the code and highlighted snippets, not a `Question` |
| FTS5 query builder | `quiz_search` | Pure function, next to its only user |
| `QuestionSearchDatabase`, `DriftQuestionSearch` | `quiz_search` | The public API exports the implementation, never the database. Opens its file with `openDatabaseFile()` from `package:quiz_persistence/database_file.dart` |
| `FakeQuestionSearch` | `quiz_app_test` | Simple in-memory matching. Keeps the store contract (hits ordered, bank-scoped) |
| `QuestionSearchBloc`, page, view, widgets | `quiz_app/lib/src/search/` | Feature-first layout |
| Highlighted text widget | `ui_kit` | Generic `AppHighlightedText` with an `AppHighlightedTextStyle` and a story, if nothing in `ui_kit` covers it |

`AppDependencies.open` creates the search store from `storageName` and the
bank id, and `close()` closes it.

Why a package of its own (decided 2026-12-03):

- It makes the line between user data and derived data physical.
  `quiz_persistence` keeps "never recreate"; `quiz_search` holds only what can
  be rebuilt.
- `tool/regen.sh` dumps schemas only in packages with a `drift_schemas/`
  directory, so the index stays out of migrations without configuration.
- Search work doesn't touch the user-data schema, a shared hotspot.
- The contract is not in `quiz_questions`: every package depends on it, so a
  feature contract there would recheck the whole repo on each change, and its
  only consumer, `quiz_app`, is Flutter anyway. Contract and implementation
  share one package because only Drift and the test fake implement it.

## 5. Items

| ID | Item | Done when |
| --- | --- | --- |
| S00 | **Dropped 2026-12-03.** The product owner decided not to measure timings: Drift + FTS5 is assumed fast enough at this size. FTS5 support is already checked in the web runtime and in `flutter test` (§2). S04 checks it on Android by running the app | — |
| S01 | **Done 2026-12-03.** `quiz_search` package with the `QuestionSearch` contract and its models. `FakeQuestionSearch` in `quiz_app_test` moves to S04, its first user | Types tested, analyzer clean |
| S02 | **Done 2026-12-03.** `QuestionSearchDatabase` and `QuestionSearchIndex` in `quiz_search`: schema, drop-and-rebuild upgrade, `ensureIndexed` with fingerprint | Tests: fresh build, no rebuild when unchanged, rebuild after a content change, two banks don't mix |
| S03 | **Done 2026-12-03.** Query builder (`fts5QueryFor`) and `DriftQuestionSearch.search` | Tests: accents, case, prefixes, `16/1987`, quotes and operators typed by the user, empty and one-character input, code lookup, section filter, ranking order, paging |
| S04 | **Done 2026-12-03, except the Android check** (no device on the machine that built it; the web build was checked with `web_screenshot.sh --step`). `FakeQuestionSearch` in `quiz_app_test` (default in `testAppDependencies`) and the search feature in `quiz_app`: bloc (debounced with `restartable()`), page, entry point on home, strings, opening a result | Bloc and widget tests with the fake, a `QuizAppRobot` flow, before/after screenshots, and a search that works in the real app on Android and web |
| S05 | **Done 2026-12-03, with S02.** Records: a decision-log entry (or ADR 0008) naming the search index as a derived database under ADR 0004, and the `quiz_persistence` README. ADR 0004, `quiz_persistence/CLAUDE.md` and `quiz_search/CLAUDE.md` already cover the rule (2026-12-03) | Docs merged in the same change as S02 |

Everything is done except checking the search on an Android device. After that, mark this plan `done` and move it to `archive/`.

## 6. Risks

- **First-launch cost.** Building the index inserts 4,475 rows once per
  edition, in the background. It is not measured (S00 was dropped). If it
  ever feels slow on a real phone, ship a prebuilt index database as an
  asset, generated by `tool/regen.sh`.
- **Web storage.** The browser may evict the database. The fingerprint check
  then rebuilds the index on the next launch. No user data is at risk.
- **Two copies in memory and on disk.** The catalog stays in memory and the
  index adds a few MB on disk. This is acceptable at the current size.
- **Speed is not the reason.** At 5,000 questions, scanning the catalog in
  memory would be about as fast. FTS5 is chosen for ranking, snippets and
  query syntax, and so the approach still holds if banks grow by orders of
  magnitude (§8).

## 7. Phase 2 (after the first version ships)

- Filter by progress (never answered, failed, mastered) by intersecting hit
  codes with `QuestionProgressStore` data in Dart.
- "Practicar estos resultados": a new `PracticeSessionConfiguration` with a fixed
  question source. Never a boolean flag (ADR 0003).
- Browse by law: a list of the distinct references, with the article removed,
  as a facet.

## 8. Alternatives considered

| Alternative | Why not |
| --- | --- |
| Scan `QuestionCatalog` in memory with accent-stripped text | Simpler and fast enough at this size. The product owner chose FTS5 on 2026-12-03 for relevance ranking, snippets, a familiar query syntax and room to grow |
| Index tables inside `QuizDatabase` | Would bring the index under ADR 0004: migrations, schema dumps and migration tests for data that is disposable |
| Make Drift the source of truth for questions | Duplicates the `.txt` sources, and every edition change becomes a data migration |
| `trigram` tokenizer | See §4.2 |
| Embeddings / semantic search | Needs a model bundled into an offline app. Out of proportion for the gain |
