import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  testWidgets('moves through onboarding, practice and an exam', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final settingsRepository = FakeSettingsRepository.closedAfterTest(
      answerShuffleEnabled: false,
    );
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.homeQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      settingsRepository: settingsRepository,
    );
    final robot = QuizAppRobot(tester);

    await robot.finishOnboarding();
    await robot.openPendingPractice();
    await robot.answer(QuestionOption.b);

    expect(studyProgress.recordedAnswers, hasLength(1));
    expect(find.text('Correcta'), findsOneWidget);

    // Back to the section choice, then home.
    await robot.back();
    await robot.back();
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.requestExit();

    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsOneWidget);
    await robot.cancelDialog();
    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsNothing);
  });
}
