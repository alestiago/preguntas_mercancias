# ADR 0004: Persistence versioning

- Status: Accepted
- Scope: Drift databases that hold user data

## Context

Question attempts and aggregate progress are user data. Drift generates the
database implementation, but generated code alone does not define how an
installed database moves between schema versions.

## Decision

Schema version 1 is the baseline (redefined on 2026-12-01, before any release;
see ADR 0007). Every released schema change must:

1. increment `QuizDatabase.schemaVersion`;
2. define an explicit forward migration from every supported prior version;
3. preserve attempts, aggregate counts, timestamps, and settings unless the
   product change explicitly supersedes them;
4. regenerate `quiz_database.g.dart`;
5. test a fresh database and upgrades from supported prior schemas.

Migrations must be deterministic and transactional where Drift permits.
Destructive recreation is allowed only for disposable developer/test databases
or after an explicit product decision that documents the user-data loss. It is
not the default response to a migration problem.

The question-bank edition is independent of the database schema version.
Changes that reinterpret stored question codes require a documented mapping or
compatibility decision in addition to a schema migration.

This record covers databases that hold user data, today `QuizDatabase`. A
database whose whole content is derived from the bundled question assets, such
as a search index, holds nothing that cannot be rebuilt. It may drop and
rebuild its tables on any schema change instead of migrating, on three
conditions: it lives in its own database file, it never stores user data, and
a decision record names it. A user-data table never goes in such a database.
Today there is one: `SearchDatabase` in `quiz_search` (2026-12-03 as
`QuestionSearchDatabase`; renamed 2026-12-08, when it gained the glossary
index; see the decision log).

## Consequences

- Checked-in generated code changes travel with schema declarations and
  migration tests.
- Application code may rely on forward upgrades rather than silently clearing
  progress.
- A schema proposal is incomplete until its migration and rollback/recovery
  implications have been reviewed.

## Related code

- [`packages/quiz_persistence/lib/src/database/quiz_database.dart`](../../packages/quiz_persistence/lib/src/database/quiz_database.dart)
- [`packages/quiz_persistence/test/`](../../packages/quiz_persistence/test/)
- [`packages/quiz_persistence/drift_schemas/`](../../packages/quiz_persistence/drift_schemas/):
  one schema dump per version, kept by `tool/regen.sh`
- [`packages/quiz_persistence/test/drift/quiz_database/migration_test.dart`](../../packages/quiz_persistence/test/drift/quiz_database/migration_test.dart):
  point 5 above
- [`packages/quiz_search/lib/src/database/search_database.dart`](../../packages/quiz_search/lib/src/database/search_database.dart):
  the derived database, which drops and recreates its tables instead
