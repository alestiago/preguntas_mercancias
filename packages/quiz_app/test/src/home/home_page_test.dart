import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  testWidgets('shows a localized load failure and retries', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    var loadCount = 0;

    await tester.pumpApp(
      loadQuestions: (_) async {
        loadCount += 1;
        if (loadCount == 1) {
          throw StateError('private loading details');
        }
        return QuizAppFixtures.questions();
      },
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    expect(find.text('No se pudo cargar el progreso.'), findsOneWidget);
    expect(find.textContaining('private loading details'), findsNothing);

    final robot = QuizAppRobot(tester);
    await robot.retry();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(loadCount, 2);
  });

  testWidgets('starts review practice from the review count', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final loadCalls = <String?>[];
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(
        QuizAppFixtures.reviewQuestions().last,
        correct: false,
      ),
    );

    await tester.pumpApp(
      loadQuestions: (section) {
        loadCalls.add(section);
        return QuizAppFixtures.loadReviewQuestions(section);
      },
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    expect(
      find.descendant(
        of: find.byKey(HomeProgressSummary.incorrectStatKey),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    final robot = QuizAppRobot(tester);
    await robot.openReviewPractice();

    expect(find.text('Por repasar'), findsOneWidget);
    expect(find.text('Pregunta 1B'), findsOneWidget);
    expect(find.text('Pregunta 1A'), findsNothing);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(loadCalls, [null]);

    await robot.answer(QuestionOption.b);

    expect(find.text('Finalizar'), findsOneWidget);

    await robot.continueSession();
    // A finished session goes back to the section choice.
    await robot.back();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(HomeProgressSummary.incorrectStatKey),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('starts pending practice from the unanswered count', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final loadCalls = <String?>[];
    await studyProgress.recordAnswer(
      QuizAppFixtures.answerRecord(QuizAppFixtures.reviewQuestions().first),
    );

    await tester.pumpApp(
      loadQuestions: (section) {
        loadCalls.add(section);
        return QuizAppFixtures.loadReviewQuestions(section);
      },
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    expect(
      find.descendant(
        of: find.byKey(HomeProgressSummary.unansweredStatKey),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    expect(find.text('Pendientes'), findsOneWidget);
    expect(find.text('Pregunta 1B'), findsOneWidget);
    expect(find.text('Pregunta 1A'), findsNothing);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);
    expect(loadCalls, [null]);

    await robot.answer(QuestionOption.b);

    expect(find.text('Finalizar'), findsOneWidget);

    await robot.continueSession();
    // A finished session goes back to the section choice.
    await robot.back();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(HomeProgressSummary.unansweredStatKey),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('starts pending practice with a ten-question batch', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    final loadCalls = <String?>[];
    final questions = QuizAppFixtures.manyQuestions(15);

    await tester.pumpApp(
      loadQuestions: (section) {
        loadCalls.add(section);
        return Future.value(
          section == null
              ? questions
              : questions
                    .where((question) => question.section == section)
                    .toList(growable: false),
        );
      },
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    expect(
      find.descendant(
        of: find.byKey(HomeProgressSummary.unansweredStatKey),
        matching: find.text('15'),
      ),
      findsOneWidget,
    );

    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    expect(find.text('Pregunta 1'), findsOneWidget);
    expect(find.text('Pregunta 1 de 15'), findsOneWidget);
    expect(loadCalls, [null]);

    for (var questionNumber = 1; questionNumber <= 5; questionNumber += 1) {
      await robot.answer(QuestionOption.a);

      await robot.continueSession();
    }

    expect(find.text('Pregunta 6'), findsOneWidget);
    expect(find.text('Pregunta 6 de 15'), findsOneWidget);
  });
}
