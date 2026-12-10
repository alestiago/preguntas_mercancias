import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  testWidgets('no session offers to change its section', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final configurations = <PracticeSessionConfiguration>[
      const PracticeSessionConfiguration.standard(),
      const PracticeSessionConfiguration.review(),
      PracticeSessionConfiguration.pending(),
      const PracticeSessionConfiguration.exam(exam: QuizAppFixtures.exam),
      const PracticeSessionConfiguration.singleQuestion(),
    ];

    for (final configuration in configurations) {
      await tester.pumpPracticePage(
        configuration,
        progressStore: progressStore,
        key: ValueKey(configuration.mode),
      );

      expect(
        find.byType(ChoiceChip),
        findsNothing,
        reason: configuration.mode.name,
      );
    }
  });

  group('title', () {
    final configuration = QuizAppFixtures.buildConfiguration(
      questionBank: const QuestionBankManifest(
        id: 'test',
        packageName: 'test',
        edition: 'test',
        sections: [
          QuestionSection(code: '1A', title: 'Derecho civil'),
          QuestionSection(code: '1B'),
        ],
        exams: [QuizAppFixtures.exam],
      ),
    );

    Future<void> pumpSession(
      WidgetTester tester,
      PracticeSessionConfiguration session,
    ) async {
      await tester.pumpPracticePage(session, configuration: configuration);
    }

    testWidgets('names the section over the kind of practice', (tester) async {
      await pumpSession(
        tester,
        PracticeSessionConfiguration.pending(section: '1A'),
      );

      expect(
        find.descendant(
          of: find.byType(AppTopBar),
          matching: find.text('Derecho civil'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppTopBar),
          matching: find.text('Pendientes'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('names a section without a title by its code', (tester) async {
      await pumpSession(
        tester,
        const PracticeSessionConfiguration.review(section: '1B'),
      );

      expect(find.byKey(PracticePageAppBar.sectionTitleKey), findsOneWidget);
      expect(find.text('1B'), findsOneWidget);
      expect(find.text('Por repasar'), findsOneWidget);
    });

    testWidgets('names only the section with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpSession(
        tester,
        PracticeSessionConfiguration.pending(section: '1A'),
      );

      expect(find.text('Derecho civil'), findsOneWidget);
      expect(find.text('Pendientes'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('names only the kind of practice for every section', (
      tester,
    ) async {
      await pumpSession(tester, PracticeSessionConfiguration.pending());

      expect(find.byKey(PracticePageAppBar.sectionTitleKey), findsNothing);
      expect(find.text('Pendientes'), findsOneWidget);
    });
  });

  testWidgets('keeps footer pinned above scrollable content', (tester) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    tester.useViewport(const TestViewport('short', Size(390, 520)));

    await tester.pumpApp(
      loadQuestions: (_) async => [QuizAppFixtures.longQuestion()],
      examRepository: progressStore,
    );

    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    final footer = find.byKey(PracticeView.footerKey);
    final footerTopBeforeScroll = tester.getTopLeft(footer).dy;
    final footerBottomBeforeScroll = tester.getBottomLeft(footer).dy;

    final lastAnswer = find.byKey(
      PracticeQuestionPanel.answerKey(QuestionOption.d),
    );
    for (var i = 0; i < 12; i += 1) {
      final lastAnswerBottom = tester.getBottomLeft(lastAnswer).dy;
      final footerTop = tester.getTopLeft(footer).dy;
      if (lastAnswerBottom < footerTop) {
        break;
      }
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
      await tester.pumpAndSettle();
    }

    expect(tester.getTopLeft(footer).dy, footerTopBeforeScroll);
    expect(tester.getBottomLeft(footer).dy, footerBottomBeforeScroll);
    expect(
      tester.getBottomLeft(lastAnswer).dy,
      lessThan(tester.getTopLeft(footer).dy),
    );
  });

  testWidgets('uses the displayed answer label in correctness feedback', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    final question = QuizAppFixtures.questions().first;

    await tester.pumpApp(
      loadQuestions: (_) async => [question],
      examRepository: progressStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    final correctButton = find.byKey(
      PracticeQuestionPanel.answerKey(QuestionOption.b),
    );
    expect(
      find.descendant(
        of: correctButton,
        matching: find.text(question.answerFor(QuestionOption.b).text),
      ),
      findsOneWidget,
    );
    final displayedOption = tester
        .widgetList<Text>(
          find.descendant(of: correctButton, matching: find.byType(Text)),
        )
        .map((text) => text.data)
        .whereType<String>()
        .firstWhere((text) => const {'A', 'B', 'C', 'D'}.contains(text));

    await robot.answer(QuestionOption.a);

    expect(find.text('Incorrecta · Era la $displayedOption'), findsOneWidget);
  });

  testWidgets('shows the verdict in the footer, in view of a long question', (
    tester,
  ) async {
    final progressStore = FakeExamRepository.closedAfterTest();
    tester.useViewport(const TestViewport('short', Size(390, 520)));

    await tester.pumpApp(
      loadQuestions: (_) async => [QuizAppFixtures.longQuestion()],
      examRepository: progressStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openPendingPractice();

    await robot.answer(QuestionOption.b);

    final verdict = find.descendant(
      of: find.byKey(PracticeView.footerKey),
      matching: find.textContaining('Incorrecta · Era la'),
    );
    expect(verdict, findsOneWidget);
    expect(tester.getTopLeft(verdict).dy, greaterThanOrEqualTo(0));
    expect(tester.getBottomLeft(verdict).dy, lessThanOrEqualTo(520));
    expect(find.text('Norma: Norma larga'), findsOneWidget);
  });
}
