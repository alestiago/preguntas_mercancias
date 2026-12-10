# quiz_database

The Drift database of the apps' user data: answers and progress, simulacros in
progress and finished, and presets. A **data client**
([ADR 0011](../../docs/decisions/0011-layers-and-repositories.md)): it holds
the tables, their migrations and how exam rules are written into columns
(`examDrawCode`, `examFeedbackCode`, `examScoringFromPoints` and their
inverses), and no domain rules. Repositories use it; features never do, and
in `quiz_app` only the composition root opens it.

A second entry point, `package:quiz_database/database_file.dart`, exports only
`openDatabaseFile()`, for packages with a database of their own, such as
`quiz_search`'s index.

## Drift generation

The tables live in `lib/src/quiz_database.dart`; the sibling `.g.dart` file is
generated and checked in. After changing a table, run `fvm exec
./tool/regen.sh packages/quiz_database` from the repository root. Never edit
generated Drift code by hand.

Every schema change follows
[ADR 0004](../../docs/decisions/0004-persistence-versioning.md): increment
`schemaVersion`, write a forward migration, and test upgrades from every
supported version. Deleting user data is not a migration strategy.

## Schema dumps and migrations

`drift_schemas/quiz_database/` holds one JSON dump of the schema per version.
`build.yaml` points Drift's `make-migrations` command at it, and
`tool/regen.sh` runs that command:

- it dumps the schema when `schemaVersion` is new;
- it fails when the tables changed but `schemaVersion` did not;
- it generates `lib/src/quiz_database.steps.dart`, with a typed `stepByStep`
  helper for writing each migration.

It also regenerates the schema test helpers in
`test/drift/quiz_database/generated/`. All of this output is generated.

[`migration_test.dart`](test/drift/quiz_database/migration_test.dart) checks
that `schemaVersion` is the latest dump, that a new database matches it, that
every older version upgrades to it, and that upgrades keep the rows and set
the right defaults. Reading those rows into models is tested where the stores
are.

To change the schema:

1. Edit the tables and increment `schemaVersion`.
2. Run `fvm exec ./tool/regen.sh packages/quiz_database`. It dumps the new
   version and generates the `stepByStep` helper.
3. Write the forward migration with `stepByStep` in `QuizDatabase.migration`.
4. Add a test to `migration_test.dart` that writes rows at the old version and
   checks they survive the upgrade (`verifier.schemaAt` and the generated
   `schema_vN.dart` data classes).

## Web runtime

Every database opens its file through `openDatabaseFile()`, which expects
`sqlite3.wasm` and `drift_worker.js` at the web application root. Each app
supplies them in its `web/` directory, and `tool/verify.sh` checks that every
app ships the same copies.
