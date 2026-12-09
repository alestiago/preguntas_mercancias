import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/src/app/quiz_app_configuration.dart';
import 'package:quiz_app/src/practice/launch/practice_launch.dart';
import 'package:quiz_app/src/practice/practice_page.dart';
import 'package:quiz_app/src/practice/session/practice_session_clock.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';
import 'package:quiz_app/src/practice/session/session_question_source.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('supports a narrow viewport with large text', (tester) async {
    final semantics = tester.ensureSemantics();
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    tester.useViewport(
      const TestViewport('narrow_large_text', Size(320, 760), textScale: 2),
    );

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      sessionClock: _FakePracticeSessionClock(Duration.zero),
      loadQuestions: (_) async => [QuizAppFixtures.longQuestion()],
    );

    expect(find.text('Anterior'), findsOneWidget);
    expect(find.text('Finalizar'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('starts a thirty-question simulacro', (tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final questions = QuizAppFixtures.simulacroQuestions();
    await progressStore.recordAnswer(
      QuestionAnswerRecord(
        questionCode: questions.first.code,
        section: questions.first.section,
        selectedOption: QuestionOption.a,
        correctOption: QuestionOption.a,
      ),
    );

    await tester.pumpApp(
      loadQuestions: (_) async => questions,
      questionProgressStore: progressStore,
    );

    expect(
      find.byKey(const ValueKey('start-simulacro-button')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('start-simulacro-button')),
        matching: find.text('30'),
      ),
      findsOneWidget,
    );

    await QuizAppRobot(tester).openExam();

    expect(find.text('Simulacro'), findsOneWidget);
    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    // The score would give away the results that the exam keeps for the end.
    expect(find.byKey(const ValueKey('score-pill')), findsNothing);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Todas'), findsNothing);
  });

  testWidgets('keeps the results for the summary by default', (tester) async {
    final semantics = tester.ensureSemantics();
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final question = QuizAppFixtures.questions().first;
    final wrongOption = QuizAppFixtures.wrongOptionFor(question);

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      sessionClock: _FakePracticeSessionClock(Duration.zero),
      loadQuestions: (_) async => [question],
    );
    await tester.tap(find.byKey(ValueKey('answer-${wrongOption.code}')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Incorrecta'), findsNothing);
    expect(find.textContaining('Respuesta correcta'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Incorrecta')), findsNothing);
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(find.byKey(const ValueKey('score-pill')), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('question-navigation-app-bar-button')),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Respondida'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('question-navigation-tile-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('next-question-button')));
    await tester.pumpAndSettle();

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
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final question = QuizAppFixtures.questions().first;
    final wrongOption = QuizAppFixtures.wrongOptionFor(question);

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      sessionClock: _FakePracticeSessionClock(Duration.zero),
      loadQuestions: (_) async => [question],
      exam: const ExamSpecification(
        id: 'immediate',
        questionCount: 30,
        feedback: ImmediateExamFeedback(),
      ),
    );
    await tester.tap(find.byKey(ValueKey('answer-${wrongOption.code}')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Incorrecta · Era la'), findsOneWidget);
    expect(find.text('0/1 (0%)'), findsOneWidget);
  });

  testWidgets('uses the same elapsed time for the live timer and summary', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final sessionClock = _FakePracticeSessionClock(const Duration(seconds: 59));

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
      sessionClock: sessionClock,
      loadQuestions: (_) async => [QuizAppFixtures.questions().first],
    );

    expect(find.text('00:59'), findsOneWidget);

    sessionClock.elapsed = const Duration(minutes: 1, seconds: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:01'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('next-question-button')));
    await tester.pumpAndSettle();

    expect(find.text('Tiempo empleado: 01:01'), findsOneWidget);
  });

  testWidgets('saves the finished simulacro, or says it could not', (
    tester,
  ) async {
    for (final failing in [false, true]) {
      final progressStore = failing
          ? _FailingExamResultStore()
          : FakeQuestionProgressStore();
      addTearDown(progressStore.close);

      await _pumpSimulacroPage(
        tester,
        progressStore: progressStore,
        sessionClock: _FakePracticeSessionClock(Duration.zero),
        loadQuestions: (_) async => [QuizAppFixtures.questions().first],
      );
      await tester.tap(find.byKey(const ValueKey('answer-A')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('next-question-button')));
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
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final sessionClock = _FakePracticeSessionClock(const Duration(seconds: 5));
    var loadCount = 0;

    await _pumpSimulacroPage(
      tester,
      progressStore: progressStore,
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
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('00:12'), findsOneWidget);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
  });

  testWidgets('opens navigation drawer and jumps to a question', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(
      find.byKey(const ValueKey('question-navigation-open-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Preguntas'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('question-navigation-tile-2')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('question-navigation-tile-2')));
    await tester.pumpAndSettle();

    expect(find.text('Preguntas'), findsNothing);
    expect(find.text('Pregunta 2 de 30'), findsOneWidget);
  });

  testWidgets('exits an unanswered simulacro without confirmation', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(find.byKey(const ValueKey('exit-practice-button')));
    await tester.pumpAndSettle();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsNothing);
  });

  testWidgets('cancels exiting an answered simulacro', (tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exit-practice-button')));
    await tester.pumpAndSettle();

    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsOneWidget);
    expect(find.text('Pausar y salir'), findsOneWidget);
    expect(find.text('Descartar intento'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Simulacro'), findsOneWidget);
    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
  });

  testWidgets('pausing leaves an answered simulacro and keeps it', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exit-practice-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pausar y salir'));
    await tester.pumpAndSettle();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(find.byKey(const ValueKey('exit-practice-button')), findsNothing);
    expect(progressStore.examAttempt!.answeredCount, 1);
    expect(find.text('Simulacro sin terminar'), findsOneWidget);
  });

  testWidgets('discarding leaves an answered simulacro and deletes it', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exit-practice-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar intento'));
    await tester.pumpAndSettle();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(progressStore.examAttempt, isNull);
    // Its answer still counts for progress.
    expect(progressStore.recordedAnswers, hasLength(1));
    expect(find.text('Simulacro sin terminar'), findsNothing);
  });

  testWidgets('system back uses the same answered-exit confirmation', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
  });

  testWidgets('cannot exit while an answer is being saved', (tester) async {
    final progressStore = _SlowQuestionProgressStore();
    addTearDown(progressStore.close);

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('exit-practice-button')));
    await tester.pump();

    expect(find.text('Pregunta 1 de 30'), findsOneWidget);
    expect(find.text('¿Qué quieres hacer con el simulacro?'), findsNothing);

    progressStore.completePendingRecords();
    await tester.pumpAndSettle();
  });

  testWidgets('finishes with skipped questions represented as unanswered', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.simulacroQuestions(),
      questionProgressStore: progressStore,
    );

    await _startSimulacro(tester);
    await tester.tap(
      find.byKey(const ValueKey('question-navigation-open-button')),
    );
    await tester.pumpAndSettle();
    final lastQuestion = find.byKey(
      const ValueKey('question-navigation-tile-30'),
    );
    await tester.ensureVisible(lastQuestion);
    await tester.pumpAndSettle();
    await tester.tap(lastQuestion);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();

    expect(find.text('Finalizar'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('next-question-button')));
    await tester.pumpAndSettle();

    expect(find.text('Resultado del simulacro'), findsOneWidget);
    expect(find.text('1/30 (3%)'), findsOneWidget);
    expect(find.textContaining('Sin responder'), findsWidgets);

    final backToHome = find.byKey(const ValueKey('back-to-home-button'));
    await tester.scrollUntilVisible(
      backToHome,
      500,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(backToHome);
    await tester.pumpAndSettle();
    expect(find.text('Tu progreso'), findsOneWidget);
  });
}

Future<void> _startSimulacro(WidgetTester tester) async {
  await QuizAppRobot(tester).openExam();
}

final class _SlowQuestionProgressStore extends FakeQuestionProgressStore {
  final List<Completer<void>> _pendingRecords = [];

  @override
  Future<void> recordAnswer(
    QuestionAnswerRecord answer, {
    ExamAttemptRecord? examAttempt,
  }) async {
    final completer = Completer<void>();
    _pendingRecords.add(completer);
    await completer.future;
    await super.recordAnswer(answer, examAttempt: examAttempt);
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

Future<void> _pumpSimulacroPage(
  WidgetTester tester, {
  required QuestionProgressStore progressStore,
  required PracticeSessionClock sessionClock,
  required Future<List<Question>> Function(String? section) loadQuestions,
  ExamSpecification exam = QuizAppFixtures.exam,
}) async {
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<QuizAppConfiguration>.value(
          value: QuizAppFixtures.configuration,
        ),
        RepositoryProvider<QuestionProgressStore>.value(value: progressStore),
        RepositoryProvider<WatchedValue<Glossary>>.value(
          value: WatchedValue(Glossary.empty),
        ),
      ],
      child: UiKitApp(
        theme: QuizAppFixtures.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PracticePage(
          launch: PracticeLaunch(
            configuration: PracticeSessionConfiguration.exam(
              exam: exam,
              shuffleAnswers: false,
            ),
            source: _TestSessionQuestionSource(loadQuestions),
          ),
          sessionClock: sessionClock,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _TestSessionQuestionSource implements SessionQuestionSource {
  const _TestSessionQuestionSource(this.loadQuestions);

  final Future<List<Question>> Function(String? section) loadQuestions;

  @override
  PracticeMode get mode => PracticeMode.exam;

  @override
  Future<SessionQuestionBatch> load(SessionQuestionRequest request) async {
    return SessionQuestionBatch(
      questions: await loadQuestions(request.section),
      hasMore: false,
    );
  }
}

final class _FailingExamResultStore extends FakeQuestionProgressStore {
  @override
  Future<void> recordExamResult(
    ExamResultRecord result, {
    required List<ExamResultQuestionRecord> questions,
  }) {
    throw StateError('Disk full.');
  }
}
