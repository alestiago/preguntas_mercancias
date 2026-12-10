# study_progress_repository: agent notes

- **Repository layer** (ADR 0011): no other repository among its
  dependencies, and no Flutter imports in the code. It is a Flutter package
  only because `quiz_database` opens files with `drift_flutter`.
- **Mastery is "ever correct" and sticky** (ADR 0002):
  `QuestionProgress.afterAnswer` is the rule. A mistake is a question whose
  last answer was wrong (ADR 0008).
- **`recordAnswer` must stay joinable**: it runs in `_database.transaction`,
  which nests inside a caller's transaction on the same database. The
  simulacro's attempt relies on it (ADR 0009).
- **It never closes the database**: whoever opened it does.
- **Schema changes happen in `quiz_database`** (ADR 0004), never here.
- **Keep `FakeStudyProgressRepository` (quiz_app_test) in step** with the
  contract.

Check: `fvm exec ../../../tool/verify.sh --only study_progress_repository` (flutter analyze --no-pub, flutter test --no-pub).
