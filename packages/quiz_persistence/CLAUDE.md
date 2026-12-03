# quiz_persistence: agent notes

See [README.md](README.md) for the store contracts. Rules agents most often get
wrong:

- **Schema changes follow [ADR 0004](../../docs/decisions/0004-persistence-versioning.md)**:
  bump `schemaVersion`, write an explicit forward migration from every
  supported version, keep user data, regenerate, and test both a fresh
  database and upgrades. Never fix a migration problem by recreating the
  database. The only exception is a database derived entirely from the
  bundled assets (such as a search index), in its own file, as ADR 0004
  describes. Never put user data in one.
- **Opening a database**: always through `openDatabaseFile()`, so every
  database shares the web runtime (`sqlite3.wasm`, `drift_worker.js`). Other
  packages import it from `package:quiz_persistence/database_file.dart`.
- **Generated code**: `lib/src/database/quiz_database.g.dart` is
  produced by `fvm dart run build_runner build`. Never edit it by hand.
- **Schema dumps**: `drift_schemas/`, `*.steps.dart` and
  `test/drift/*/generated/` come from `tool/regen.sh` (Drift's
  `make-migrations`). A dump is fixed once its version exists. If regen says
  the schema "differs from the current schema", you changed tables without
  incrementing `schemaVersion`. Steps for a schema change are in the README
  ("Schema dumps and migrations").
- **`build_runner` says "Tried to delete from package not in the build"**: a file
  was renamed in a dependency. Delete `.dart_tool/build` and run it again.
- **Public API**: `lib/quiz_persistence.dart` must not export the Drift database
  or generated row types. The app uses stores and models only. The second
  entry point, `lib/database_file.dart`, exports `openDatabaseFile()` and
  nothing else.
- **Contracts are observable behavior**: watch streams emit the current value
  first, history is newest-first and bounded, and `recordAnswer` is one
  transaction. Fakes in `packages/quiz_app_test/lib/src/fakes/` must keep these contracts too.
  Update them when a contract changes.
- **Bank-scoped**: a store reads, writes and clears only its `bankId`. Bank IDs and
  question codes are stored user data once an app is released.
- **Names**: the database name and preference prefix come from the app. Changing
  them after release loses users' data.
- **Ownership**: whoever creates a store calls `close()` once.
- **Hotspot**: the schema file conflicts easily across parallel branches.
  Coordinate through the issue before changing it.

Check: `fvm exec ../../tool/verify.sh --only packages/quiz_persistence` (`--changed`
also picks up `quiz_app`, `pm_app` and `widgetbook`, which depend on this package).
