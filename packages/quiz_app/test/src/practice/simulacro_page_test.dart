import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('supports a narrow viewport with large text', (tester) async {
    final semantics = tester.ensureSemantics();
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    tester.useViewport(
      const TestViewport('narrow_large_text', Size(320, 760), textScale: 2),
    );

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      studyProgress: studyProgress,
      sessionClock: _FakePracticeSessionClock(Duration.zero),
      loadQuestions: (_) async => [QuizAppFixtures.longQuestion()],
    );

    expect(find.text('Anterior'), findsOneWidget);
    expect(find.text('Finalizar'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  group('definitions of terms', () {
    List<AppTextAnnotation> promptAnnotations(WidgetTester tester) => tester
        .widget<AppAnnotatedText>(find.byType(AppAnnotatedText))
        .annotations;

    testWidgets('are hidden by the official exam, as in a real exam', (
      tester,
    ) async {
      final question = QuizAppFixtures.questionWithGlossaryTerm();

      await _pumpSimulacroPage(
        tester,
        progressStore: FakeExamRepository.closedAfterTest(),
        sessionClock: _FakePracticeSessionClock(Duration.zero),
        loadQuestions: (_) async => [question],
        glossary: QuizAppFixtures.glossary(),
      );

      expect(find.text(question.prompt, findRichText: true), findsOneWidget);
      expect(promptAnnotations(tester), isEmpty);
    });

    testWidgets('are linked when the simulacro keeps them', (tester) async {
      final question = QuizAppFixtures.questionWithGlossaryTerm();

      await _pumpSimulacroPage(
        tester,
        progressStore: FakeExamRepository.closedAfterTest(),
        sessionClock: _FakePracticeSessionClock(Duration.zero),
        loadQuestions: (_) async => [question],
        exam: const ExamSpecification(
          id: 'quick',
          questionCount: 10,
          termDefinitions: AvailableExamTermDefinitions(),
        ),
        glossary: QuizAppFixtures.glossary(),
      );

      final annotation = promptAnnotations(tester).single;
      expect(annotation.range.textInside(question.prompt), 'EPOC');
    });
  });

  testWidgets('starts a thirty-question simulacro', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final questions = QuizAppFixtures.simulacroQuestions();
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(questions.first),
    );

    await tester.pumpApp(
      loadQuestions: (_) async => questions,
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    expect(
      find.byKey(HomeProgressSummary.startSimulacroButtonKey),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(HomeProgressSummary.startSimulacroButtonKey),
        matching: find.text('30'),
      ),
      findsOneWidget,
    );

    await QuizAppRobot(tester).openExam();

    expect(find.text('Simulacro'), findsOneWidget);
    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    // The score would give away the results that the exam keeps for the end.
    expect(find.byKey(PracticePageAppBar.scorePillKey), findsNothing);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Todas'), findsNothing);
  });

  testWidgets('keeps the results for the summary by default', (tester) async {
    final semantics = tester.ensureSemantics();
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final question = QuizAppFixtures.questions().first;
    final wrongOption = QuizAppFixtures.wrongOptionFor(question);

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      studyProgress: studyProgress,
      sessionClock: _FakePracticeSessionClock(Duration.zero),
      loadQuestions: (_) async => [question],
    );
    final robot = QuizAppRobot(tester);
    await robot.answer(wrongOption);

    expect(find.textContaining('Incorrecta'), findsNothing);
    expect(find.textContaining('Respuesta correcta'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Incorrecta')), findsNothing);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.byKey(PracticePageAppBar.scorePillKey), findsNothing);

    await robot.openQuestionNavigator();
    expect(find.bySemanticsLabel('Respondida'), findsOneWidget);
    await robot.openQuestion(1);

    await robot.continueSession();

    expect(find.text('0/1 (0%)'), findsOneWidget);
    expect(
      find.text('${question.code}\nCorrecta: ${question.correctAnswer.text}'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('shows each result right away when the exam says so', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final question = QuizAppFixtures.questions().first;
    final wrongOption = QuizAppFixtures.wrongOptionFor(question);

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      studyProgress: studyProgress,
      sessionClock: _FakePracticeSessionClock(Duration.zero),
      loadQuestions: (_) async => [question],
      exam: const ExamSpecification(
        id: 'immediate',
        questionCount: 30,
        feedback: ImmediateExamFeedback(),
      ),
    );
    await QuizAppRobot(tester).answer(wrongOption);

    expect(find.textContaining('Incorrecta · Era la'), findsOneWidget);
    expect(find.text('0/1 (0%)'), findsOneWidget);
  });

  testWidgets('uses the same elapsed time for the live timer and summary', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final sessionClock = _FakePracticeSessionClock(const Duration(seconds: 59));

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      studyProgress: studyProgress,
      sessionClock: sessionClock,
      loadQuestions: (_) async => [QuizAppFixtures.questions().first],
    );

    expect(find.text('00:59'), findsOneWidget);

    sessionClock.elapsed = const Duration(minutes: 1, seconds: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:01'), findsOneWidget);

    final robot = QuizAppRobot(tester);
    await robot.answer(QuestionOption.a);
    await robot.continueSession();

    expect(find.text('Tiempo empleado: 01:01'), findsOneWidget);
  });

  testWidgets('saves the finished simulacro, or says it could not', (
    tester,
  ) async {
    for (final failing in [false, true]) {
      final progressStore = failing
          ? _FailingExamResultStore()
          : FakeExamRepository();
      addTearDown(progressStore.close);

      await _pumpSimulacroPage(
        tester,
        progressStore: progressStore,
        sessionClock: _FakePracticeSessionClock(Duration.zero),
        loadQuestions: (_) async => [QuizAppFixtures.questions().first],
      );
      await QuizAppRobot(tester).answer(QuestionOption.a);
      // Two frames, not settling: the result is saved in the background.
      await tester.tap(find.byKey(PracticeSessionFooter.nextKey));
      await tester.pump();
      await tester.pump();

      expect(find.text('Resultado del simulacro'), findsOneWidget);
      expect(
        find.text('No se pudo guardar el simulacro en el historial.'),
        failing ? findsOneWidget : findsNothing,
      );
      expect(progressStore.recordedExamResults, hasLength(failing ? 0 : 1));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('retry keeps the original session clock', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final sessionClock = _FakePracticeSessionClock(const Duration(seconds: 5));
    var loadCount = 0;

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      studyProgress: studyProgress,
      sessionClock: sessionClock,
      loadQuestions: (_) async {
        loadCount += 1;
        if (loadCount == 1) {
          throw StateError('Initial load failed.');
        }
        return [QuizAppFixtures.questions().first];
      },
    );

    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('No se pudieron cargar las preguntas.'), findsOneWidget);
    expect(find.textContaining('Initial load failed'), findsNothing);

    sessionClock.elapsed = const Duration(seconds: 12);
    await QuizAppRobot(tester).retry();

    expect(find.text('00:12'), findsOneWidget);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
  });

  testWidgets('opens navigation drawer and jumps to a question', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.openQuestionNavigator();

    expect(find.text('Preguntas'), findsOneWidget);
    expect(find.byKey(QuestionNavigationDrawer.tileKey(2)), findsOneWidget);

    await robot.openQuestion(2);

    expect(find.text('Preguntas'), findsNothing);
    expect(find.text('Pregunta 2 de 30'), findsOneWidget);
  });

  testWidgets('asks before leaving a simulacro without answers', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.requestExit();

    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsOneWidget);

    await robot.cancelDialog();

    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
  });

  testWidgets('cancels exiting an answered simulacro', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.requestExit();

    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsOneWidget);
    expect(find.text('Pausar y salir'), findsOneWidget);
    expect(find.text('Descartar intento'), findsOneWidget);

    await robot.cancelDialog();

    expect(find.text('Simulacro'), findsOneWidget);
    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
  });

  testWidgets('pausing leaves an answered simulacro and keeps it', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.pauseSimulacro();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(find.byKey(ExitPracticeIconButton.exitButtonKey), findsNothing);
    expect(progressStore.examAttempt!.answeredCount, 1);
    expect(find.text('Simulacro sin terminar'), findsOneWidget);
  });

  testWidgets('discarding leaves an answered simulacro and deletes it', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await robot.discardSimulacroOnExit();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(progressStore.examAttempt, isNull);
    // Its answer still counts for progress.
    expect(studyProgress.recordedAnswers, hasLength(1));
    expect(find.text('Simulacro sin terminar'), findsNothing);
  });

  testWidgets('system back uses the same answered-exit confirmation', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.answer(QuestionOption.a);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsOneWidget);

    await robot.cancelDialog();

    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
  });

  testWidgets('cannot exit while an answer is being saved', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final progressStoreProgress = _SlowStudyProgressRepository();
    addTearDown(progressStore.close);

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: progressStoreProgress,
    );

    await QuizAppRobot(tester).openExam();
    // Frames only, not settling: the answer is still being saved.
    await tester.tap(
      find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.a)),
    );
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.tap(find.byKey(ExitPracticeIconButton.exitButtonKey));
    await tester.pump();

    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsNothing);

    progressStoreProgress.completePendingRecords();
    await tester.pumpAndSettle();
  });

  testWidgets('finishes with skipped questions represented as unanswered', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openExam();
    await robot.openQuestionNavigator();
    await robot.openQuestion(30);
    await robot.answer(QuestionOption.a);

    expect(find.text('Finalizar'), findsOneWidget);
    await robot.continueSession();

    expect(find.text('Resultado del simulacro'), findsOneWidget);
    expect(find.text('1/30 (3%)'), findsOneWidget);
    expect(find.textContaining('Sin responder'), findsWidgets);

    await robot.leaveSummary();
    expect(find.text('Tu progreso'), findsOneWidget);
  });
}

final class _SlowStudyProgressRepository extends FakeStudyProgressRepository {
  final List<Completer<void>> _pendingRecords = [];

  @override
  Future<void> recordAnswer(QuestionAnswerRecord answer) async {
    final completer = Completer<void>();
    _pendingRecords.add(completer);
    await completer.future;
    await super.recordAnswer(answer);
  }

  void completePendingRecords() {
    for (final completer in _pendingRecords) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }
}

final class _FakePracticeSessionClock implements PracticeSessionClock {
  _FakePracticeSessionClock(this.elapsed);

  @override
  Duration elapsed;
}

/// A simulacro of [exam] on its own page, answers in source order.
Future<void> _pumpSimulacroPage(
  WidgetTester tester, {
  required ExamRepository progressStore,
  StudyProgressRepository? studyProgress,
  required PracticeSessionClock sessionClock,
  required TestQuestionLoader loadQuestions,
  ExamSpecification exam = QuizAppFixtures.exam,
  Glossary glossary = Glossary.empty,
}) {
  return tester.pumpPracticePage(
    PracticeSessionConfiguration.exam(exam: exam, shuffleAnswers: false),
    loadQuestions: loadQuestions,
    progressStore: progressStore,
    studyProgress: studyProgress,
    sessionClock: sessionClock,
    glossary: glossary,
  );
}

final class _FailingExamResultStore extends FakeExamRepository {
  @override
  Future<void> recordExamResult(
    ExamResultRecord result, {
    required List<ExamResultQuestionRecord> questions,
  }) {
    throw StateError('Disk full.');
  }
}
