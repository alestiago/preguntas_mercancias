# quiz_app_test

Test helpers for the quiz apps. Use it in `dev_dependencies` only. The one
exception is `package:quiz_app_test/fixtures.dart`, `QuizAppFixtures` without
the test framework: the Widgetbook catalog depends on it to show the same data.

| API | Use |
| --- | --- |
| `FakeExamRepository`, `FakeStudyProgressRepository`, `FakeExamPresetRepository`, `FakeSettingsRepository` | Fakes that keep the repositories' contracts. Like the real ones, the exam fake knows nothing of answers: a test that sets up or checks answers passes a `FakeStudyProgressRepository` to `pumpApp` (`studyProgressRepository:`) and uses it |
| `QuizAppFixtures.questions()`, `.exam`, `.configuration`, `.examAttempt()`… | Fixtures that belong to no product |
| `tester.pumpApp()`, `tester.pumpLocalizedPage()`, `tester.pumpPracticePage()` | The whole app, one page, or a practice session on its own page, with fakes |
| `QuizAppRobot` | Moves through the app like a user: `openExam()`, `answer(QuestionOption.a)`… |
| `runQuizAppScreenshots(configuration)` | The screenshot journeys every app runs (`tool/agent/screenshots.sh`) |
