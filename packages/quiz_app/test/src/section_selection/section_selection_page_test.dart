import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  final configuration = QuizAppFixtures.buildConfiguration(
    questionBank: const QuestionBankManifest(
      id: 'test',
      packageName: 'test',
      edition: 'test',
      sections: [
        QuestionSection(code: '1A', title: 'Derecho civil'),
        QuestionSection(code: '1B', title: 'Derecho mercantil'),
      ],
      exams: [QuizAppFixtures.exam],
    ),
  );

  /// The count of the row of [section], or of every section when null.
  Finder countOf(String? section) => find.descendant(
    of: find.byKey(SectionSelectionView.rowKey(section)),
    matching: find.byKey(SectionSelectionView.countKey(section)),
  );

  String countTextOf(String? section) =>
      (countOf(section).evaluate().single.widget as Text).data!;

  Future<FakeExamRepository> pumpWithMissedQuestion(
    WidgetTester tester,
    String questionCode,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    await studyProgress.recordAnswer(
      QuestionAnswerRecord(
        questionCode: questionCode,
        section: questionCode.substring(0, 2),
        selectedOption: QuestionOption.a,
        correctOption: QuestionOption.b,
      ),
    );
    await tester.pumpApp(
      configuration: configuration,
      loadQuestions: QuizAppFixtures.loadReviewQuestions,
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );
    return progressStore;
  }

  testWidgets('offers every section first, then each one by name', (
    tester,
  ) async {
    await pumpWithMissedQuestion(tester, '1A01001');

    final robot = QuizAppRobot(tester);
    await robot.openPendingSectionSelection();

    expect(find.text('¿Qué quieres practicar?'), findsOneWidget);
    expect(find.text('Todas las materias'), findsOneWidget);
    expect(countTextOf(null), '1');
    expect(find.text('Derecho civil'), findsOneWidget);
    expect(countTextOf('1A'), '0');
    expect(find.text('Derecho mercantil'), findsOneWidget);
    expect(countTextOf('1B'), '1');
    expect(find.text('0 de 1 correctas'), findsNWidgets(2));
  });

  testWidgets('practices only the chosen section', (tester) async {
    await pumpWithMissedQuestion(tester, '1A01001');
    final robot = QuizAppRobot(tester);

    await robot.openPendingPractice(section: '1B');

    expect(find.text('Derecho mercantil'), findsOneWidget);
    expect(find.text('Pendientes'), findsOneWidget);
    expect(find.text('Pregunta 1B'), findsOneWidget);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);

    await robot.back();

    expect(find.text('¿Qué quieres practicar?'), findsOneWidget);
  });

  testWidgets('practices every section from all of them', (tester) async {
    await pumpWithMissedQuestion(tester, '1A01001');

    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    expect(find.byKey(PracticePageAppBar.sectionTitleKey), findsNothing);
    expect(find.text('Pregunta 1B'), findsOneWidget);
  });

  testWidgets('counts the questions to review in review practice', (
    tester,
  ) async {
    await pumpWithMissedQuestion(tester, '1B01001');
    final robot = QuizAppRobot(tester);

    await robot.openReviewSectionSelection();

    expect(find.text('¿Qué quieres practicar?'), findsOneWidget);
    expect(countTextOf(null), '1');
    expect(countTextOf('1A'), '0');
    expect(countTextOf('1B'), '1');

    await robot.chooseSection('1B');

    expect(find.text('Derecho mercantil'), findsOneWidget);
    expect(find.text('Pregunta 1B'), findsOneWidget);
  });

  testWidgets('keeps a section with nothing to practice from starting', (
    tester,
  ) async {
    await pumpWithMissedQuestion(tester, '1A01001');
    final robot = QuizAppRobot(tester);
    await robot.openPendingSectionSelection();

    await robot.chooseSection('1A');

    expect(find.text('¿Qué quieres practicar?'), findsOneWidget);
    expect(find.text('Pregunta 1A'), findsNothing);
  });

  testWidgets('a bank with one section practices without asking', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final studyProgress = FakeStudyProgressRepository.closedAfterTest();
    await tester.pumpApp(
      configuration: QuizAppFixtures.buildConfiguration(
        questionBank: const QuestionBankManifest(
          id: 'test',
          packageName: 'test',
          edition: 'test',
          sections: [QuestionSection(code: '1A', title: 'Derecho civil')],
          exams: [QuizAppFixtures.exam],
        ),
      ),
      loadQuestions: (_) async => [QuizAppFixtures.reviewQuestions().first],
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
    );

    final robot = QuizAppRobot(tester);
    await robot.openPendingSectionSelection();

    expect(find.text('¿Qué quieres practicar?'), findsNothing);
    expect(find.text('Pregunta 1A'), findsOneWidget);
  });
}
