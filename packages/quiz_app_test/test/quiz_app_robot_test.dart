import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  testWidgets('moves through onboarding, practice and an exam', (tester) async {
    final progressStore = FakeQuestionProgressStore();
    final settingsStore = FakeSettingsStore(answerShuffleEnabled: false);
    addTearDown(progressStore.close);
    addTearDown(settingsStore.close);
    await tester.pumpApp(
      loadQuestions: (_) async => buildHomeQuestions(),
      questionProgressStore: progressStore,
      settingsStore: settingsStore,
    );
    final robot = QuizAppRobot(tester);

    await robot.finishOnboarding();
    await robot.openPendingPractice();
    await robot.answer(QuestionOption.b);

    expect(progressStore.recordedAnswers, hasLength(1));
    expect(find.text('Correcta'), findsOneWidget);

    await robot.back();
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.requestExit();

    expect(
      find.text('¿Seguro que quieres salir del simulacro?'),
      findsOneWidget,
    );
    await robot.cancelDialog();
    expect(find.text('¿Seguro que quieres salir del simulacro?'), findsNothing);
  });
}
