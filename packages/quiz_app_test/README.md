# quiz_app_test

Test helpers for the quiz apps. Use it in `dev_dependencies` only. The one
exception is `package:quiz_app_test/fixtures.dart`, `QuizAppFixtures` without
the test framework: the Widgetbook catalog depends on it to show the same data.

| API | Use |
| --- | --- |
| `FakeQuestionProgressStore`, `FakeSettingsStore` | Stores that keep the real contracts (see `quiz_persistence`) |
| `QuizAppFixtures.questions()`, `.exam`, `.configuration`, `.examAttempt()`… | Fixtures that belong to no product |
| `tester.pumpApp()`, `tester.pumpLocalizedPage()` | The whole app, or one page, with fakes |
| `QuizAppRobot` | Moves through the app like a user: `openExam()`, `answer(QuestionOption.a)`… |
| `runQuizAppScreenshots(configuration)` | The screenshot journeys every app runs (`tool/agent/screenshots.sh`) |
