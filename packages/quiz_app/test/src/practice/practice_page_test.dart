import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/src/app/quiz_app_configuration.dart';
import 'package:quiz_app/src/practice/launch/practice_launch.dart';
import 'package:quiz_app/src/practice/practice_page.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';
import 'package:quiz_app/src/practice/session/session_question_source.dart';
import 'package:quiz_app/src/practice/widgets/practice_section_selector.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('empty sessions use each mode section-selector capability', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final configurations = <PracticeSessionConfiguration>[
      const PracticeSessionConfiguration.standard(),
      const PracticeSessionConfiguration.review(),
      PracticeSessionConfiguration.pending(),
      const PracticeSessionConfiguration.exam(exam: testExam),
      const PracticeSessionConfiguration.singleQuestion(),
    ];

    for (final configuration in configurations) {
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<QuizAppConfiguration>.value(
              value: testConfiguration,
            ),
            RepositoryProvider<QuestionProgressStore>.value(
              value: progressStore,
            ),
          ],
          child: UiKitApp(
            theme: testTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PracticePage(
              key: ValueKey(configuration.mode),
              launch: PracticeLaunch(
                configuration: configuration,
                source: _EmptyQuestionSource(configuration.mode),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(PracticeSectionSelector),
        configuration.allowsSectionSelection ? findsOneWidget : findsNothing,
        reason: configuration.mode.name,
      );
    }
  });

  testWidgets('keeps footer pinned above scrollable content', (tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    tester.useViewport(const TestViewport('short', Size(390, 520)));

    await tester.pumpApp(
      loadQuestions: (_) async => [buildLongQuestion()],
      questionProgressStore: progressStore,
    );

    await tester.tap(find.byKey(const ValueKey('home-unanswered-stat')));
    await tester.pumpAndSettle();

    final footer = find.byKey(const ValueKey('practice-session-footer'));
    final footerTopBeforeScroll = tester.getTopLeft(footer).dy;
    final footerBottomBeforeScroll = tester.getBottomLeft(footer).dy;

    final lastAnswer = find.byKey(const ValueKey('answer-D'));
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
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final question = buildQuestions().first;

    await tester.pumpApp(
      loadQuestions: (_) async => [question],
      questionProgressStore: progressStore,
    );
    await tester.tap(find.byKey(const ValueKey('home-unanswered-stat')));
    await tester.pumpAndSettle();

    final correctButton = find.byKey(const ValueKey('answer-B'));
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

    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();

    expect(find.text('Incorrecta · Era la $displayedOption'), findsOneWidget);
  });

  testWidgets('shows the verdict in the footer, in view of a long question', (
    tester,
  ) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    tester.useViewport(const TestViewport('short', Size(390, 520)));

    await tester.pumpApp(
      loadQuestions: (_) async => [buildLongQuestion()],
      questionProgressStore: progressStore,
    );
    await tester.tap(find.byKey(const ValueKey('home-unanswered-stat')));
    await tester.pumpAndSettle();

    final wrongAnswer = find.byKey(const ValueKey('answer-B'));
    await tester.ensureVisible(wrongAnswer);
    await tester.pumpAndSettle();
    await tester.tap(wrongAnswer);
    await tester.pumpAndSettle();

    final verdict = find.descendant(
      of: find.byKey(const ValueKey('practice-session-footer')),
      matching: find.textContaining('Incorrecta · Era la'),
    );
    expect(verdict, findsOneWidget);
    expect(tester.getTopLeft(verdict).dy, greaterThanOrEqualTo(0));
    expect(tester.getBottomLeft(verdict).dy, lessThanOrEqualTo(520));
    expect(find.text('Norma: Norma larga'), findsOneWidget);
  });
}

final class _EmptyQuestionSource implements SessionQuestionSource {
  const _EmptyQuestionSource(this.mode);

  @override
  final PracticeMode mode;

  @override
  Future<SessionQuestionBatch> load(SessionQuestionRequest request) async {
    return SessionQuestionBatch(questions: const [], hasMore: false);
  }
}
