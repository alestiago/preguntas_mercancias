# quiz_app_test: agent notes

- **Reuse, don't copy**: a helper used by tests of two packages belongs here.
  Generic ones (no quiz types) go in `flutter_test_kit`.
- **Fakes keep the store contracts** of `quiz_persistence` (current value first,
  newest first, bounded history). Change them together.
- **Build `AppDependencies` with `testAppDependencies`**: it fakes every
  dependency a test doesn't pass, so a new dependency changes one place.
- **Journeys go through `QuizAppRobot`**, so a renamed key breaks one place.
- **Screenshot journeys** (`quiz_app_screenshots.dart`) use fixed data: fixed
  answers and times, `Random(0)`, shuffling off. Keep it that way, or two runs
  stop being comparable. When you add a screen, add a journey.

Check: `fvm exec ../../tool/verify.sh --only quiz_app_test --only quiz_app`.
