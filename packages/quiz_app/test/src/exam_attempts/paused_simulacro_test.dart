import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  late FakeExamRepository progressStore;
  late FakeStudyProgressRepository studyProgress;
  late List<Question> questions;

  setUp(() {
    progressStore = FakeExamRepository.closedAfterTest();
    studyProgress = FakeStudyProgressRepository.closedAfterTest();
    questions = QuizAppFixtures.simulacroQuestions();
  });

  Future<QuizAppRobot> pumpApp(
    WidgetTester tester, {
    List<Question>? bank,
  }) async {
    await tester.pumpApp(
      loadQuestions: (_) async => bank ?? questions,
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      settingsRepository: FakeSettingsRepository.closedAfterTest(
        answerShuffleEnabled: false,
        onboardingCompleted: true,
      ),
    );
    return QuizAppRobot(tester);
  }

  String promptOf(String code) =>
      questions.firstWhere((question) => question.code == code).prompt;

  testWidgets('pauses, survives closing the app and finishes later', (
    tester,
  ) async {
    var robot = await pumpApp(tester);
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.continueSession();
    await robot.answer(QuestionOption.b);
    await robot.continueSession();

    await robot.pauseSimulacro();

    final paused = progressStore.examAttempt!;
    expect(paused.answeredCount, 2);
    expect(paused.currentPosition, 2);
    expect(find.text('Simulacro sin terminar'), findsOneWidget);
    expect(find.textContaining('2 de 30 respondidas'), findsOneWidget);

    // The app closes and opens again.
    await tester.pumpWidget(const SizedBox.shrink());
    robot = await pumpApp(tester);
    expect(find.text('Simulacro sin terminar'), findsOneWidget);

    await robot.resumePendingSimulacro();

    expect(find.text('Pregunta 3 de 30'), findsOneWidget);
    expect(
      find.text(promptOf(paused.questions[2].questionCode)),
      findsOneWidget,
    );

    await robot.openQuestionNavigator();
    await robot.openQuestion(30);
    await robot.answer(QuestionOption.a);
    await robot.continueSession();

    expect(find.text('Resultado del simulacro'), findsOneWidget);
    // The answers from before and after the pause: two right, one wrong.
    expect(find.text('2/30 (7%)'), findsOneWidget);
    final (result, _) = progressStore.recordedExamResults.single;
    expect(result.id, paused.id);
    expect(result.startedAt, paused.startedAt);
    expect(result.settings, paused.settings);
    expect(
      studyProgress.recordedAnswers.map((answer) => answer.examSessionId),
      everyElement(paused.id),
    );
    expect(progressStore.examAttempt, isNull);
  });

  testWidgets('continues with the answers in the order they were shown', (
    tester,
  ) async {
    final drawn = questions.take(3).toList();
    progressStore.examAttempt = QuizAppFixtures.examAttempt(
      drawn,
      answeredCount: 1,
      currentPosition: 1,
      answerOrders: {
        drawn[1].code: const [
          QuestionOption.d,
          QuestionOption.c,
          QuestionOption.b,
          QuestionOption.a,
        ],
      },
    );
    final robot = await pumpApp(tester);

    await robot.resumePendingSimulacro();

    expect(find.text('Pregunta 2 de 3'), findsOneWidget);
    expect(
      tester
          .getTopLeft(
            find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.d)),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.a)),
            )
            .dy,
      ),
    );

    // The first question stays answered and locked.
    await robot.previousQuestion();
    expect(find.text('Pregunta 1 de 3'), findsOneWidget);
    await robot.answer(QuestionOption.b);
    expect(studyProgress.recordedAnswers, isEmpty);
  });

  testWidgets('saves where it is when the app goes to the background', (
    tester,
  ) async {
    final robot = await pumpApp(tester);
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.continueSession();
    expect(progressStore.examAttempt!.currentPosition, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pumpAndSettle();

    expect(progressStore.examAttempt!.currentPosition, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });

  testWidgets('pauses a simulacro without answers', (tester) async {
    final robot = await pumpApp(tester);
    await robot.openExam();

    await robot.pauseSimulacro();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(progressStore.examAttempt!.answeredCount, 0);
    expect(find.text('Simulacro sin terminar'), findsOneWidget);
  });

  testWidgets('discards a simulacro without answers', (tester) async {
    final robot = await pumpApp(tester);
    await robot.openExam();

    await robot.discardSimulacroOnExit();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(progressStore.examAttempt, isNull);
    expect(find.text('Simulacro sin terminar'), findsNothing);
  });

  testWidgets('discards the simulacro in progress from home', (tester) async {
    progressStore.examAttempt = QuizAppFixtures.examAttempt(
      questions.take(3).toList(),
      answeredCount: 1,
    );
    final robot = await pumpApp(tester);

    await robot.discardPendingSimulacro();

    expect(progressStore.examAttempt, isNull);
    expect(find.text('Simulacro sin terminar'), findsNothing);
  });

  testWidgets('continues from the history, under "En curso"', (tester) async {
    progressStore.examAttempt = QuizAppFixtures.examAttempt(
      questions.take(3).toList(),
      answeredCount: 1,
      settings: const ExamResultSettings(
        presetName: 'Repaso rápido',
        questionCount: 3,
        feedback: ImmediateExamFeedback(),
      ),
    );
    final robot = await pumpApp(tester);

    await robot.openHistory();

    expect(find.text('En curso'), findsOneWidget);
    expect(find.text('Repaso rápido'), findsOneWidget);
    expect(find.textContaining('1 de 3 respondidas · 08:41'), findsOneWidget);

    await robot.resumePendingSimulacro();

    expect(find.text('Pregunta 1 de 3'), findsOneWidget);
  });

  group('starting another simulacro', () {
    setUp(() {
      progressStore.examAttempt = QuizAppFixtures.examAttempt(
        questions.take(3).toList(),
        answeredCount: 2,
      );
    });

    testWidgets('shows the one in progress in the setup', (tester) async {
      final robot = await pumpApp(tester);

      await robot.openSimulacroSetup();

      expect(find.text('Nuevo simulacro'), findsOneWidget);
      expect(find.text('Simulacro sin terminar'), findsOneWidget);

      await robot.resumePendingSimulacro();

      expect(find.text('Pregunta 1 de 3'), findsOneWidget);
    });

    testWidgets('asks to discard the one in progress first', (tester) async {
      final robot = await pumpApp(tester);

      await robot.openSimulacroSetup();
      await robot.startSimulacro();

      expect(
        find.text(
          'Tienes un simulacro a medias (2 de 3 respondidas). '
          'Si empiezas otro, se descartará.',
        ),
        findsOneWidget,
      );
      await robot.confirmReplacingPendingSimulacro();

      expect(find.text('Pregunta 1 de 30'), findsOneWidget);
      expect(progressStore.examAttempt, isNull);
    });

    testWidgets('retaking a result asks to discard it too', (tester) async {
      final result = await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(3).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 1, 18),
      );
      final robot = await pumpApp(tester);

      await robot.openHistory();
      await robot.openExamResult(result.id);
      await robot.retakeExam();
      expect(
        find.textContaining('Tienes un simulacro a medias'),
        findsOneWidget,
      );
      await robot.confirmReplacingPendingSimulacro();

      expect(find.text('Pregunta 1 de 3'), findsOneWidget);
      expect(progressStore.examAttempt, isNull);
    });

    testWidgets('cancelling keeps the one in progress', (tester) async {
      final robot = await pumpApp(tester);

      await robot.openSimulacroSetup();
      await robot.startSimulacro();
      await robot.cancelDialog();

      expect(find.text('Nuevo simulacro'), findsOneWidget);
      expect(progressStore.examAttempt, isNotNull);
    });
  });

  group('questions that left the bank', () {
    testWidgets('are dropped when it continues', (tester) async {
      final removed = Question(
        code: '9Z00001',
        section: '1A',
        prompt: 'Pregunta retirada',
        answers: questions.first.answers,
        correctOption: QuestionOption.a,
      );
      progressStore.examAttempt = QuizAppFixtures.examAttempt([
        removed,
        ...questions.take(2),
      ]);
      final robot = await pumpApp(tester);

      await robot.resumePendingSimulacro();

      expect(find.text('Pregunta 1 de 2'), findsOneWidget);
      expect(find.text(questions.first.prompt), findsOneWidget);
    });

    testWidgets('discard it when none is left', (tester) async {
      progressStore.examAttempt = QuizAppFixtures.examAttempt(
        questions.take(2).toList(),
      );
      final robot = await pumpApp(tester, bank: questions.skip(2).toList());

      await robot.resumePendingSimulacro();

      expect(
        find.text(
          'Las preguntas de ese simulacro ya no están en el banco, '
          'así que se ha descartado.',
        ),
        findsOneWidget,
      );
      expect(progressStore.examAttempt, isNull);
      expect(find.text('Tu progreso'), findsOneWidget);
    });
  });
}
