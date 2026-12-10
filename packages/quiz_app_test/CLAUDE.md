# quiz_app_test: agent notes

- **Reuse, don't copy**: a helper used by tests of two packages belongs here.
  Generic ones (no quiz types) go in `flutter_test_kit`.
- **Fakes keep the repositories' contracts** (current value first,
  newest first, bounded history). Change them together. Their watches use
  `WatchedValue`, so a change right after the first value is never missed.
- **Never await a fake's watch in a widget test**: in fake time it never
  completes. Read the fake's getter instead (`answerShuffleEnabled`,
  `examAttempt`, `presets`).
- **Fixtures go through `QuizAppFixtures`** (`QuizAppFixtures.examAttempt(...)`,
  `QuizAppFixtures.exam`). Each fixture is a private function or value in a
  part file of `src/fixtures/quiz_app_fixtures.dart`, one file per kind, and
  the class publishes it as a `static const` tear-off (`static final` for
  values that can't be const). Part files can't import: add imports to
  `quiz_app_fixtures.dart`. Document the fixture on its class member, which
  is what callers see. Widgetbook imports them through `lib/fixtures.dart`,
  so the fixtures library never imports `flutter_test` or anything that does.
- **Build `AppDependencies` with `testAppDependencies`**: it fakes every
  dependency a test doesn't pass, so a new dependency changes one place.
- **Repositories over fake clients**: `QuestionBankRepository` has no fake
  (ADR 0011). `testAppDependencies` builds the real one over fake loads, and a
  page tested alone gets one from `testQuestionBank(glossary: ...)`.
- **Journeys go through `QuizAppRobot`**, so a renamed key breaks one place.
  It finds widgets by the keys they declare (`PracticeSessionFooter.nextKey`,
  from `package:quiz_app/testing.dart`), never by key strings.
- **Screenshot journeys** (`quiz_app_screenshots.dart`) use fixed data: fixed
  answers and times, `Random(0)`, shuffling off. Keep it that way, or two runs
  stop being comparable. When you add a screen, add a journey.

Check: `fvm exec ../../tool/verify.sh --only quiz_app_test --only quiz_app`.
