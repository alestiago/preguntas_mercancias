import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_app/src/practice/summary/practice_summary_page.dart';
import 'package:quiz_app/src/practice/summary/widgets/exam_score_header.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('renders score, elapsed time, and question results', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final questions = QuizAppFixtures.questions();
    final summary = _summaryOf(questions, {
      questions.first.code: QuestionOption.b,
      questions.last.code: QuestionOption.b,
    }, elapsedTime: const Duration(minutes: 1, seconds: 1));

    await tester.pumpLocalizedPage(
      PracticeSummaryPage(
        summary: summary,
        returnDestination: PracticeSummaryReturnDestination.home,
      ),
    );

    expect(find.text('Resultado del simulacro'), findsOneWidget);
    expect(find.text('1/2 (50%)'), findsOneWidget);
    expect(find.text('Tiempo empleado: 01:01'), findsOneWidget);
    expect(find.text('Detalle de respuestas'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('summary-question-1A01001')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('summary-question-1A01002')),
      findsOneWidget,
    );
    expect(find.text('Volver al inicio'), findsOneWidget);
    expect(find.bySemanticsLabel('Correcta'), findsOneWidget);
    expect(find.bySemanticsLabel('Incorrecta'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('shows the right answer of every question missed', (
    tester,
  ) async {
    final questions = QuizAppFixtures.questions();
    final [correct, incorrect, ...] = questions;
    final summary = _summaryOf(
      [correct, incorrect],
      {
        correct.code: correct.correctOption,
        incorrect.code: QuizAppFixtures.wrongOptionFor(incorrect),
      },
      elapsedTime: Duration.zero,
    );

    await tester.pumpLocalizedPage(
      PracticeSummaryPage(
        summary: summary,
        returnDestination: PracticeSummaryReturnDestination.home,
      ),
    );

    expect(find.text(correct.code), findsOneWidget);
    expect(
      find.text('${incorrect.code}\nCorrecta: ${incorrect.correctAnswer.text}'),
      findsOneWidget,
    );
  });

  testWidgets('labels unanswered results and the history destination', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final question = QuizAppFixtures.questions().first;
    final summary = _summaryOf(
      [question],
      const {},
      elapsedTime: Duration.zero,
    );

    await tester.pumpLocalizedPage(
      PracticeSummaryPage(
        summary: summary,
        returnDestination: PracticeSummaryReturnDestination.answerHistory,
      ),
    );

    expect(
      find.text(
        '${question.code} · Sin responder\n'
        'Correcta: ${question.correctAnswer.text}',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Sin responder'), findsOneWidget);
    expect(find.text('Volver al historial'), findsOneWidget);
    expect(find.text('Volver al inicio'), findsNothing);
    semantics.dispose();
  });

  testWidgets('shows a question that left the bank by its code', (
    tester,
  ) async {
    final summary = PracticeSummary(
      questions: const [
        PracticeSummaryQuestion(
          questionCode: '1Z99999',
          section: '1Z',
          correctOption: QuestionOption.c,
          selectedOption: QuestionOption.a,
          question: null,
        ),
      ],
      elapsedTime: Duration.zero,
      scoreRatio: 0,
    );

    await tester.pumpLocalizedPage(
      PracticeSummaryPage(
        summary: summary,
        returnDestination: PracticeSummaryReturnDestination.answerHistory,
      ),
    );

    expect(find.text('Pregunta no disponible'), findsOneWidget);
    expect(find.text('1Z99999'), findsOneWidget);
    expect(find.text('0/1 (0%)'), findsOneWidget);
  });

  group('points', () {
    PracticeSummary summaryScoredWith(ExamScoring scoring) {
      final [correct, incorrect, ...] = QuizAppFixtures.questions();
      return PracticeSummary(
        questions: [
          PracticeSummaryQuestion.of(
            correct,
            selectedOption: correct.correctOption,
          ),
          PracticeSummaryQuestion.of(
            incorrect,
            selectedOption: QuizAppFixtures.wrongOptionFor(incorrect),
          ),
        ],
        elapsedTime: Duration.zero,
        scoring: scoring,
        scoreRatio: scoring.scoreRatio(
          correctCount: 1,
          incorrectCount: 1,
          unansweredCount: 0,
        ),
      );
    }

    testWidgets('a result that scores in points shows them', (tester) async {
      await tester.pumpLocalizedPage(
        PracticeSummaryPage(
          summary: summaryScoredWith(
            const PointsExamScoring(incorrectPoints: -0.25),
          ),
          returnDestination: PracticeSummaryReturnDestination.home,
        ),
      );

      expect(find.text('0,75 de 2 puntos', findRichText: true), findsOneWidget);
      expect(find.text('−0,25'), findsNWidgets(2));
      expect(find.text('1/2 (38%)'), findsNothing);
    });

    testWidgets('one point per correct answer keeps the count', (tester) async {
      await tester.pumpLocalizedPage(
        PracticeSummaryPage(
          summary: summaryScoredWith(const PointsExamScoring()),
          returnDestination: PracticeSummaryReturnDestination.home,
        ),
      );

      expect(find.text('1/2 (50%)'), findsOneWidget);
      expect(find.byType(ExamScoreHeader), findsNothing);
      expect(find.text('+1'), findsNothing);
    });
  });

  group('settings of the result', () {
    testWidgets('open from the top bar of a saved simulacro', (tester) async {
      final progressStore = FakeQuestionProgressStore.closedAfterTest();
      final questions = QuizAppFixtures.questions();
      final result = await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions,
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 2, 18),
        settings: ExamResultSettings(
          presetName: 'Con penalización',
          questionCount: questions.length,
          feedback: const EndOfExamFeedback(),
          scoring: const PointsExamScoring(incorrectPoints: -0.25),
          draw: const MistakesFirstExamDraw(),
        ),
      );
      await tester.pumpApp(
        loadQuestions: (_) async => questions,
        questionProgressStore: progressStore,
      );
      final robot = QuizAppRobot(tester);

      await robot.openHistory();
      await robot.openExamResult(result.id);
      await robot.openExamResultSettings();

      expect(find.text('Ajustes del simulacro'), findsOneWidget);
      expect(find.text('Con penalización'), findsOneWidget);
      expect(find.text('Fallos'), findsOneWidget);
      expect(find.text('−0,25'), findsOneWidget);
    });

    testWidgets('are not offered outside a simulacro', (tester) async {
      await tester.pumpLocalizedPage(
        PracticeSummaryPage(
          summary: _summaryOf(
            QuizAppFixtures.questions(),
            const {},
            elapsedTime: Duration.zero,
          ),
          returnDestination: PracticeSummaryReturnDestination.home,
        ),
      );

      expect(
        find.byKey(const ValueKey('exam-result-settings-button')),
        findsNothing,
      );
    });
  });

  group('studying from a result', () {
    testWidgets('reviews the missed questions, then comes back', (
      tester,
    ) async {
      final progressStore = FakeQuestionProgressStore.closedAfterTest();
      await tester.pumpApp(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        questionProgressStore: progressStore,
      );
      final robot = QuizAppRobot(tester);

      await robot.openExam();
      await robot.answer(QuestionOption.a);
      await robot.continueSession();
      await robot.answer(QuestionOption.a);
      await robot.continueSession();
      await robot.reviewMistakes();

      expect(find.text('Repasar falladas'), findsOneWidget);
      expect(find.text('Primera pregunta'), findsOneWidget);

      await robot.answer(QuestionOption.b);
      await robot.continueSession();

      expect(find.text('Resultado del simulacro'), findsOneWidget);
      expect(find.text('1/2 (50%)'), findsOneWidget);
    });

    testWidgets('retakes a saved simulacro and comes back to the history', (
      tester,
    ) async {
      final progressStore = FakeQuestionProgressStore.closedAfterTest();
      final questions = QuizAppFixtures.questions();
      final result = await QuizAppFixtures.saveExamResult(
        progressStore,
        questions: questions,
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 2, 18),
      );
      await tester.pumpApp(
        loadQuestions: (_) async => questions,
        questionProgressStore: progressStore,
      );
      final robot = QuizAppRobot(tester);

      await robot.openHistory();
      await robot.openExamResult(result.id);
      await robot.retakeExam();

      expect(find.text('Pregunta 1 de 2'), findsOneWidget);
      expect(find.text(questions.first.prompt), findsOneWidget);

      await robot.answer(questions.first.correctOption);
      await robot.continueSession();
      await robot.answer(questions.last.correctOption);
      await robot.continueSession();

      expect(find.text('2/2 (100%)'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('review-mistakes-button')),
        findsNothing,
      );

      await robot.leaveSummary();

      expect(progressStore.recordedExamResults, hasLength(2));
      expect(find.byKey(const ValueKey('history-exams-tab')), findsOneWidget);
    });

    testWidgets('offers no study actions without an exam', (tester) async {
      await tester.pumpLocalizedPage(
        PracticeSummaryPage(
          summary: _summaryOf(
            QuizAppFixtures.questions(),
            const {},
            elapsedTime: Duration.zero,
          ),
          returnDestination: PracticeSummaryReturnDestination.home,
        ),
      );

      expect(
        find.byKey(const ValueKey('review-mistakes-button')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('retake-exam-button')), findsNothing);
    });
  });
}

PracticeSummary _summaryOf(
  List<Question> questions,
  Map<String, QuestionOption> selectedOptionsByQuestionCode, {
  required Duration elapsedTime,
}) {
  final entries = [
    for (final question in questions)
      PracticeSummaryQuestion.of(
        question,
        selectedOption: selectedOptionsByQuestionCode[question.code],
      ),
  ];
  final correctCount = entries.where((entry) => entry.isCorrect).length;
  return PracticeSummary(
    questions: entries,
    elapsedTime: elapsedTime,
    scoreRatio: entries.isEmpty ? 0 : correctCount / entries.length,
  );
}
