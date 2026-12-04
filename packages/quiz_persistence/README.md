# quiz_persistence

Persistence adapters for Preguntas Mercancías. The package stores question
attempts, aggregate progress and finished exams in Drift, and device preferences (answer
shuffle, onboarding completion) in shared preferences. It depends on the pure `quiz_questions` domain for canonical
option identity and does not depend on Flutter asset loading.

## Responsibilities

| API | Production implementation | Data |
| --- | --- | --- |
| `QuestionProgressStore` | `DriftQuestionProgressStore` | Every answer attempt, per-question aggregate counts, last selection, timestamps, and finished exams with their questions and a copy of their settings, and the simulacro in progress (ADR 0009) |
| `ExamPresetStore` | `DriftExamPresetStore` | Simulacro presets of a bank (the bank's defaults copied on first read), and the last exam or preset started (ADR 0008) |
| `SettingsStore` | `SharedPreferencesSettingsStore` | Whether answer choices are shuffled; whether onboarding was completed |

`QuestionProgressStore.recordAnswer` writes the attempt and its aggregate
progress in one database transaction. `recordExamResult` writes an exam and
its questions in one transaction, and rejects questions that don't add up to
the exam's counts. Clearing progress removes attempts, progress, exams and the simulacro in
progress together, and keeps presets.
A bank has one simulacro in progress at most: saving one replaces any other.
`recordAnswer(answer, examAttempt: …)` saves the answer and the attempt in
one transaction, and `recordExamResult` deletes the attempt with its id.
`openDriftStores` opens both Drift stores on one database file; each store
must be closed, and the database closes with the last one.
The settings store is independent, so resetting question progress does not
reset the shuffle preference. When no preference has been saved,
`SharedPreferencesSettingsStore` defaults answer shuffling to enabled and
onboarding to not completed. The onboarding flag has no watch stream because
only app startup reads it.

## Store contracts

The public interfaces in `lib/src/stores` are the source of truth. In summary:

- Snapshot and settings watch streams emit the current value after each
  subscription, then later observed values.
- Answer-history reads and emissions are bounded by a caller-supplied positive
  limit and report whether an older prefix exists. They are newest first;
  Drift breaks equal timestamps by newest insertion first. Increasing the
  limit grows the prefix without offset drift when new attempts arrive, but
  callers must not use tie order as record identity. An optional set of
  question codes limits the history to those questions (such as a search's
  matches) before it is bounded; an empty set matches nothing.
- Exam results follow the same rules: bounded, newest finished first, with
  equal finish times ordered by the larger id first. Their questions load
  apart, in the order they were asked. `loadExamResultsByIds` finds the
  results that answers' `examSessionId`s belong to; abandoned exams have
  none.
- Drift watchers observe writes made by another store backed by the same
  database. The shared-preferences watcher only reports successful writes made
  through its own store instance.
- Future failures are thrown to the caller; watch failures are emitted as
  stream errors. Adapters do not translate storage failures into user-facing
  messages.
- The component that creates a store owns it and must call `close()` exactly
  once after all consumers are finished. Injected feature BLoCs are consumers,
  not owners. Production ownership sits with `AppDependenciesOwner`.

Tests and fakes implementing these interfaces must preserve these observable
contracts without reproducing the entire persistence implementation.

The primary `quiz_persistence.dart` entry point deliberately does not export
`QuizDatabase` or generated Drift table/row types. Those are adapter
implementation details; application features consume stores and persistence
models.

## Drift generation

The table declarations live in
`lib/src/database/quiz_database.dart`; the sibling `.g.dart` file is
generated and checked in. After changing a table or database declaration, run
from this package directory:

```sh
fvm dart run build_runner build
```

Do not edit generated Drift code by hand.

The current schema version is 4. Every schema change must follow the accepted
[persistence versioning decision](../../docs/decisions/0004-persistence-versioning.md):
increment the schema version, provide a forward migration, and test upgrades
from every supported prior version. Silently deleting user progress is not a
migration strategy.

## Schema dumps and migrations

`drift_schemas/quiz_database/` holds one JSON dump of the schema per version.
`build.yaml` points Drift's `make-migrations` command at it. `tool/regen.sh`
runs that command:

- it dumps the schema when `schemaVersion` is new;
- it fails when the tables changed but `schemaVersion` did not;
- from the second version on, it generates
  `lib/src/database/quiz_database.steps.dart`, with a typed `stepByStep`
  helper for writing each migration.

It also regenerates the schema test helpers in
`test/drift/quiz_database/generated/`. All of this output is generated, so
never edit it by hand.

[`migration_test.dart`](test/drift/quiz_database/migration_test.dart) checks
three things:

- `schemaVersion` is the latest dumped version;
- a new database matches the latest dump;
- every older version upgrades to the latest one.

To change the schema:

1. Edit the tables and increment `schemaVersion`.
2. Run `fvm exec ./tool/regen.sh packages/quiz_persistence`. It dumps the new
   version and generates the `stepByStep` helper.
3. Write the forward migration with `stepByStep` in `QuizDatabase.migration`.
4. Add a test to `migration_test.dart` that writes rows at the old version and
   checks they survive the upgrade (`verifier.schemaAt` and the generated
   `schema_vN.dart` data classes).

## Web runtime

Every database opens its file through `openDatabaseFile()`
(`package:quiz_persistence/database_file.dart` for other packages), which expects
`sqlite3.wasm` and `drift_worker.js` at the web application root. Each app
supplies them in its `web/` directory, and `tool/verify.sh` checks that every
app ships the same copies. Keep deployment output compatible with those URIs.

## Test and analyze

```sh
fvm flutter analyze --no-pub
fvm flutter test --no-pub --test-randomize-ordering-seed=random
```

Run `fvm exec ./tool/verify.sh` from the repository root before submitting a
change.
