import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  testWidgets('shows recent answers and opens one-question practice', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final settingsRepository = FakeSettingsRepository.closedAfterTest(
      answerShuffleEnabled: false,
      onboardingCompleted: true,
    );
    final [first, second] = QuizAppFixtures.questions();
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(
        first,
        correct: false,
        answeredAt: DateTime(2026, 8, 2, 10),
      ),
    );
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(
        second,
        answeredAt: DateTime(2026, 8, 2, 11),
      ),
    );

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      settingsRepository: settingsRepository,
    );

    final robot = QuizAppRobot(tester);
    await robot.openHistory();
    await robot.showAnswerHistory();

    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('dom, 2 ago 2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AnswerHistoryDateHeader.headerKey('dom, 2 ago 2026')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text('Segunda pregunta'), findsOneWidget);
    expect(find.text('Primera pregunta'), findsOneWidget);
    expect(find.text('Elegida: Respuesta A'), findsNWidgets(2));
    expect(find.textContaining('Correcta:'), findsNothing);
    expect(find.text('1A01002 · 11:00'), findsOneWidget);
    expect(find.text('11:00'), findsNothing);
    final selectedAnswerText = tester.widget<Text>(
      find.text('Elegida: Respuesta A').first,
    );
    expect(selectedAnswerText.maxLines, 1);
    expect(selectedAnswerText.overflow, TextOverflow.ellipsis);
    expect(find.text('dom, 2 ago 2026 11:00'), findsNothing);

    expect(
      tester.getTopLeft(find.text('Segunda pregunta')).dy,
      lessThan(tester.getTopLeft(find.text('Primera pregunta')).dy),
    );

    await tester.tap(find.text('Segunda pregunta'));
    await tester.pumpAndSettle();

    expect(find.text('Segunda pregunta'), findsOneWidget);
    expect(find.text('Primera pregunta'), findsNothing);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(find.text('Todas'), findsNothing);
    expect(find.text('Simulacro'), findsNothing);
    expect(find.byKey(PracticePageAppBar.elapsedTimeKey), findsNothing);
    expect(find.byKey(PracticePageAppBar.navigatorButtonKey), findsNothing);
    expect(
      tester
          .getTopLeft(
            find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.a)),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.b)),
            )
            .dy,
      ),
    );
    expect(
      tester
          .getTopLeft(
            find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.b)),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.c)),
            )
            .dy,
      ),
    );
    expect(
      tester
          .getTopLeft(
            find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.c)),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.byKey(PracticeQuestionPanel.answerKey(QuestionOption.d)),
            )
            .dy,
      ),
    );

    await robot.answer(QuestionOption.a);
    expect(find.text('Finalizar'), findsOneWidget);

    await robot.continueSession();

    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Resumen'), findsNothing);
  });

  testWidgets('keeps canonical answer text after shuffled practice', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => [QuizAppFixtures.questions().first],
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );
    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    final canonicalAnswer = find.byKey(
      PracticeQuestionPanel.answerKey(QuestionOption.a),
    );
    expect(
      find.descendant(of: canonicalAnswer, matching: find.text('Respuesta A')),
      findsOneWidget,
    );
    await robot.answer(QuestionOption.a);

    Navigator.of(tester.element(find.text('Primera pregunta'))).pop();
    await tester.pumpAndSettle();
    // Back from the section choice to home.
    await robot.back();
    await robot.openHistory();
    await robot.showAnswerHistory();

    expect(find.text('Elegida: Respuesta A'), findsOneWidget);
  });

  testWidgets('displays history entries whose question is unavailable', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    await studyProgress.recordAnswer(
      QuestionAnswerRecord(
        questionCode: 'missing',
        section: '1A',
        selectedOption: QuestionOption.c,
        correctOption: QuestionOption.a,
        answeredAt: DateTime(2026, 8, 2, 11),
      ),
    );

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );
    final robot = QuizAppRobot(tester);
    await robot.openHistory();
    await robot.showAnswerHistory();

    expect(find.text('Pregunta no disponible'), findsOneWidget);
    expect(find.text('Elegida: C'), findsOneWidget);
    expect(find.text('missing · 11:00'), findsOneWidget);
  });

  testWidgets('shows a localized history failure and retries', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );
    final robot = QuizAppRobot(tester);
    await robot.openHistory();
    await robot.showAnswerHistory();

    studyProgress.emitSnapshotError(StateError('private storage details'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo cargar el historial.'), findsOneWidget);
    expect(find.textContaining('private storage details'), findsNothing);

    await robot.retry();

    expect(
      find.text('Todavía no has respondido ninguna pregunta.'),
      findsOneWidget,
    );
  });

  testWidgets('folds a simulacro\'s answers and filters incorrect ones', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final [first, second] = QuizAppFixtures.questions();
    final result = await QuizAppFixtures.saveExamResult(
      progressStore,
      questions: [first, second],
      examId: QuizAppFixtures.exam.id,
      startedAt: DateTime(2026, 12, 2, 18),
    );
    for (final (index, question) in [first, second].indexed) {
      await studyProgress.recordAnswer(
        QuizAppFixtures.answerRecord(
          question,
          correct: index == 0,
          answeredAt: DateTime(2026, 12, 2, 18, index + 1),
          examSessionId: result.id,
        ),
      );
    }
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );
    final robot = QuizAppRobot(tester);

    await robot.openHistory();
    await robot.showAnswerHistory();

    expect(find.text('Simulacro · 1/2 (50%)'), findsOneWidget);
    expect(find.text(first.prompt), findsNothing);

    await tester.tap(find.text('Simulacro · 1/2 (50%)'));
    await tester.pumpAndSettle();

    expect(find.text(first.prompt), findsOneWidget);
    expect(find.text(second.prompt), findsOneWidget);

    await robot.toggleOnlyIncorrectAnswers();

    // The simulacro stays open, now with its incorrect answer only.
    expect(find.text(first.prompt), findsNothing);
    expect(find.text(second.prompt), findsOneWidget);

    // The filter survives a visit to the other tab.
    await robot.showExamHistory();
    await robot.showAnswerHistory();

    expect(find.text(first.prompt), findsNothing);
    expect(find.text(second.prompt), findsOneWidget);
  });

  group('answers search', () {
    Future<QuizAppRobot> pumpHistoryWithAnswers(
      WidgetTester tester, {
      required List<(Question, bool)> answers,
    }) async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      for (final (index, (question, isCorrect)) in answers.indexed) {
        await studyProgress.recordAnswer(
          QuizAppFixtures.answerRecord(
            question,
            correct: isCorrect,
            answeredAt: DateTime(2026, 12, 2, 10 + index),
          ),
        );
      }
      await tester.pumpApp(
        loadQuestions: (_) async => QuizAppFixtures.homeQuestions(),
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
      );
      final robot = QuizAppRobot(tester);
      await robot.openHistory();
      await robot.showAnswerHistory();
      return robot;
    }

    testWidgets('shows only the answers to the questions it matches', (
      tester,
    ) async {
      final [first, second, third] = QuizAppFixtures.homeQuestions();
      final robot = await pumpHistoryWithAnswers(
        tester,
        answers: [
          (first, false),
          (second, false),
          (first, true),
          (third, true),
        ],
      );

      await robot.searchAnswerHistory('primera');

      expect(find.text(first.prompt), findsNWidgets(2));
      expect(find.text(second.prompt), findsNothing);
      expect(find.text(third.prompt), findsNothing);

      // "Solo falladas" still applies to the answers found.
      await robot.toggleOnlyIncorrectAnswers();

      expect(find.text(first.prompt), findsOneWidget);

      await robot.clearAnswerHistorySearch();

      expect(find.text(first.prompt), findsOneWidget);
      expect(find.text(second.prompt), findsOneWidget);
      expect(find.text(third.prompt), findsNothing);
    });

    testWidgets('says when no answer matches', (tester) async {
      final [first, second, _] = QuizAppFixtures.homeQuestions();
      final robot = await pumpHistoryWithAnswers(
        tester,
        answers: [(first, true), (second, false)],
      );

      await robot.searchAnswerHistory('tercera');

      expect(
        find.text('Ninguna de tus respuestas coincide con «tercera».'),
        findsOneWidget,
      );

      await robot.searchAnswerHistory('primera');
      await robot.toggleOnlyIncorrectAnswers();

      expect(
        find.text(
          'Ninguna respuesta fallada de las cargadas coincide con «primera».',
        ),
        findsOneWidget,
      );
    });

    testWidgets('keeps the search when switching tabs', (tester) async {
      final [first, second, _] = QuizAppFixtures.homeQuestions();
      final robot = await pumpHistoryWithAnswers(
        tester,
        answers: [(first, true), (second, false)],
      );

      await robot.searchAnswerHistory('segunda');
      await robot.showExamHistory();
      await robot.showAnswerHistory();

      expect(find.text('segunda'), findsOneWidget);
      expect(find.text(first.prompt), findsNothing);
      expect(find.text(second.prompt), findsOneWidget);
    });
  });

  group('simulacros tab', () {
    testWidgets('lists a saved simulacro and reopens its result', (
      tester,
    ) async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.simulacroQuestions();
      final result = await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(3).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 2, 18),
      );
      await tester.pumpApp(
        loadQuestions: (_) async => questions,
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
      );
      final robot = QuizAppRobot(tester);

      await robot.openHistory();

      expect(find.text('Examen oficial · 24:13'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);

      await robot.openExamResult(result.id);

      expect(find.text('Resultado del simulacro'), findsOneWidget);
      expect(find.text('1/3 (33%)'), findsOneWidget);
      expect(find.text('Tiempo empleado: 24:13'), findsOneWidget);
      expect(find.text(questions.first.prompt), findsOneWidget);

      await robot.leaveSummary();

      expect(find.byKey(ExamHistoryTile.resultKey(result.id)), findsOneWidget);
    });

    testWidgets('shows the score trend from two simulacros on', (tester) async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.simulacroQuestions();
      await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(4).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 1),
      );
      await tester.pumpApp(
        loadQuestions: (_) async => questions,
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
      );
      final robot = QuizAppRobot(tester);
      final semantics = tester.ensureSemantics();

      await robot.openHistory();

      expect(find.text('Evolución de la nota'), findsNothing);

      await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(2).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 2),
      );
      await tester.pumpAndSettle();

      expect(find.text('Evolución de la nota'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Evolución de la nota en los últimos 2 simulacros, '
          'del más antiguo al más reciente: 25 %, 50 %.',
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('leaves other settings out of the score trend', (tester) async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.simulacroQuestions();
      await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(4).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 1),
      );
      await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(10).toList(),
        examId: 'quick',
        startedAt: DateTime(2026, 12, 2),
        settings: const ExamResultSettings(
          presetName: 'Repaso rápido',
          questionCount: 10,
          feedback: ImmediateExamFeedback(),
          searchText: 'frenos',
        ),
      );
      await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(2).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 3),
      );
      await tester.pumpApp(
        loadQuestions: (_) async => questions,
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
      );
      final semantics = tester.ensureSemantics();

      await QuizAppRobot(tester).openHistory();

      expect(
        find.bySemanticsLabel(
          'Evolución de la nota en los últimos 2 simulacros, '
          'del más antiguo al más reciente: 25 %, 50 %.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Repaso rápido · Búsqueda: «frenos» ·'),
        findsOneWidget,
      );
      expect(find.text('1/10'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('retakes a preset result with the settings it had', (
      tester,
    ) async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.simulacroQuestions();
      // The preset no longer exists: the result keeps a copy of it.
      final result = await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions.take(3).toList(),
        examId: 'custom-1',
        startedAt: DateTime(2026, 12, 2, 18),
        settings: const ExamResultSettings(
          presetName: 'Mi simulacro',
          questionCount: 3,
          feedback: ImmediateExamFeedback(),
        ),
      );
      await tester.pumpApp(
        loadQuestions: (_) async => questions,
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
      );
      final robot = QuizAppRobot(tester);

      await robot.openHistory();
      await robot.openExamResult(result.id);
      await robot.retakeExam();

      expect(find.text('Pregunta 1 de 3'), findsOneWidget);
      for (var index = 0; index < 3; index += 1) {
        await robot.answer(QuestionOption.a);
        await robot.continueSession();
      }

      final (retake, _) = progressStore.recordedExamResults.last;
      expect(retake.examId, 'custom-1');
      expect(retake.settings, result.settings);
    });

    testWidgets('starts a simulacro from the empty tab', (tester) async {
      await tester.pumpApp(
        loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
        examRepository: FakeExamRepository.closedAfterTest(),
      );
      final robot = QuizAppRobot(tester);

      await robot.openHistory();

      expect(
        find.text(
          'Aún no has terminado ningún simulacro. '
          'Los que termines a partir de ahora aparecerán aquí.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(ExamHistoryView.startExamButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo simulacro'), findsOneWidget);
      await robot.startSimulacro();

      expect(find.text('Pregunta 1 de 30'), findsOneWidget);

      await robot.discardSimulacroOnExit();

      // The simulacro replaced the history, so leaving it goes home.
      expect(
        find.byKey(HomeProgressSummary.startSimulacroButtonKey),
        findsOneWidget,
      );
    });

    testWidgets('shows a simulacro once it is finished', (tester) async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      await tester.pumpApp(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
      );
      final robot = QuizAppRobot(tester);

      await robot.openExam();
      await robot.answer(QuestionOption.b);
      await robot.continueSession();
      await robot.answer(QuestionOption.b);
      await robot.continueSession();
      await robot.leaveSummary();
      await robot.openHistory();

      final result = progressStore.recordedExamResults.single.$1;
      expect(find.byKey(ExamHistoryTile.resultKey(result.id)), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
    });
  });
}
