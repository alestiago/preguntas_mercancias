# exam_repository: agent notes

- **Repository layer** (ADR 0011): no other repository among its
  dependencies (`study_progress_repository` is a dev dependency, for tests
  only), and no Flutter imports in the code. It is a Flutter package only
  because `quiz_database` opens files with `drift_flutter`.
- **An attempt and its answer save together** (ADR 0009):
  `recordExamAnswer` runs the answer's write inside its transaction. Keep
  the test that a failed attempt undoes the answer.
- **A result keeps a copy of its settings** (ADR 0008); never read a preset
  to show an old result.
- **It never closes the database**: whoever opened it does.
- **Schema changes happen in `quiz_database`** (ADR 0004), never here.
- **Keep `FakeExamRepository` (quiz_app_test) in step** with the contract.

Check: `fvm exec ../../../tool/verify.sh --only exam_repository` (flutter analyze --no-pub, flutter test --no-pub).
