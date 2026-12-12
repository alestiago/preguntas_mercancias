# quiz_database: agent notes

See [README.md](README.md) for generation and migrations. Rules agents most
often get wrong:

- **Data client** (ADR 0011): tables, migrations and column codecs, never
  domain rules. Only repositories and stores depend on it; a feature
  (`quiz_app`) never does.
- **Schema changes follow [ADR 0004](../../docs/decisions/0004-persistence-versioning.md)**:
  bump `schemaVersion`, write an explicit forward migration from every
  supported version, keep user data, regenerate, and test both a fresh
  database and upgrades. Never fix a migration problem by recreating the
  database. The only exception is a database derived entirely from the
  bundled assets (such as a search index), in its own file.
- **Opening a database**: always through `openDatabaseFile()`, so every
  database shares the web runtime (`sqlite3.wasm`, `drift_worker.js`). Other
  packages import it from `package:quiz_database/database_file.dart`.
- **Generated code**: `lib/src/quiz_database.g.dart`, `*.steps.dart`,
  `drift_schemas/` and `test/drift/*/generated/` come from `tool/regen.sh`.
  A dump is fixed once its version exists. If regen says the schema "differs
  from the current schema", you changed tables without incrementing
  `schemaVersion`.
- **Column codes are stored user data**: the codes of `examDrawCode`,
  `examFeedbackCode` and `examTermDefinitionsCode` never change after a
  release.
- **`build_runner` says "Tried to delete from package not in the build"**: a
  file was renamed in a dependency. Delete `.dart_tool/build` and run it again.
- **Hotspot**: the schema file conflicts easily across parallel branches.
  Coordinate through the issue before changing it.

Check: `fvm exec ../../tool/verify.sh --only quiz_database` (flutter analyze --no-pub, flutter test --no-pub).
