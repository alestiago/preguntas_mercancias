# exam_preset_repository: agent notes

- **Repository layer** (ADR 0011): no other repository among its
  dependencies, and no Flutter imports in the code. It is a Flutter package
  only because `quiz_database` opens files with `drift_flutter`.
- **It never closes the database**: whoever opened it does, after every
  repository using it. `close()` releases only what the repository owns.
- **Schema changes happen in `quiz_database`** (ADR 0004), never here.
- **Preset ids and draw, feedback and term definitions codes are stored
  user data.**
- **Keep `FakeExamPresetRepository` (quiz_app_test) in step** with the
  contract.

Check: `fvm exec ../../../tool/verify.sh --only exam_preset_repository` (flutter analyze --no-pub, flutter test --no-pub).
