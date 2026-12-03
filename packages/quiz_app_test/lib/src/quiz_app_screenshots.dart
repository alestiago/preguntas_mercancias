import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'fakes/fake_question_progress_store.dart';
import 'fakes/fake_settings_store.dart';
import 'fixtures/exam_result_fixtures.dart';
import 'fixtures/question_fixtures.dart';
import 'quiz_app_robot.dart';
import 'test_app_dependencies.dart';

/// Takes the same screenshots of every app: each journey at each
/// [TestViewport], with the app's real questions.
///
/// Call it from an app's `test_screenshots/screenshots_test.dart`, and run it
/// with `tool/screenshots.sh`. The data is fixed (the same answers, times and
/// exam draw), so a difference between two runs is a difference in the app.
void runQuizAppScreenshots(QuizAppConfiguration configuration) {
  late QuestionCatalog catalog;
  final savedExamStartedAt = DateTime(2026, 5, 1, 9);

  setUpAll(() async {
    await loadAppFonts();
    catalog = await loadQuestionCatalogFrom(configuration.questionBank)();
  });

  Future<QuizAppRobot> start(
    WidgetTester tester,
    TestViewport viewport, {
    bool answered = true,
    bool onboarded = true,
    bool loadFails = false,
  }) async {
    tester.useViewport(viewport);
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    final settingsStore = FakeSettingsStore.closedAfterTest(
      answerShuffleEnabled: false,
      onboardingCompleted: onboarded,
    );
    if (answered) {
      // The first question answered correctly, the second one not.
      for (final (index, question) in catalog.questions.take(2).indexed) {
        await progressStore.recordAnswer(
          QuestionAnswerRecord(
            questionCode: question.code,
            section: question.section,
            selectedOption: index == 0
                ? question.correctOption
                : wrongOptionFor(question),
            correctOption: question.correctOption,
            answeredAt: DateTime(2026, 5, 1, 10 + index),
          ),
        );
      }
      // Three simulacros, so the history shows a trend: 25 %, 50 %, 33 %.
      for (final (daysBefore, questionCount) in [(2, 4), (1, 2), (0, 3)]) {
        await saveExamResult(
          progressStore,
          questions: catalog.questions.take(questionCount).toList(),
          examId: configuration.mainExam.id,
          startedAt: savedExamStartedAt.subtract(Duration(days: daysBefore)),
        );
      }
      // The latest simulacro's answers, which fold into one history row.
      // They repeat the outcomes above, so home doesn't change.
      for (final (index, question) in catalog.questions.take(2).indexed) {
        await progressStore.recordAnswer(
          QuestionAnswerRecord(
            questionCode: question.code,
            section: question.section,
            selectedOption: index == 0
                ? question.correctOption
                : wrongOptionFor(question),
            correctOption: question.correctOption,
            answeredAt: savedExamStartedAt.add(Duration(minutes: 5 + index)),
            examSessionId: savedExamStartedAt.microsecondsSinceEpoch,
          ),
        );
      }
    }

    await tester.pumpWidget(
      QuizApp(
        configuration: configuration,
        dependencies: testAppDependencies(
          questionProgressStore: progressStore,
          settingsStore: settingsStore,
          loadQuestionCatalog: () async =>
              loadFails ? throw StateError('Load failed.') : catalog,
          random: Random(0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return QuizAppRobot(tester);
  }

  /// A question that is not answered yet, to answer it in a screenshot.
  Question firstPendingQuestion() => catalog.questions[2];

  for (final viewport in TestViewport.all) {
    String name(String journey) => '${journey}_${viewport.name}';

    screenshotTest('onboarding (${viewport.name})', (tester) async {
      await start(tester, viewport, onboarded: false);
      await takeScreenshot(tester, name('onboarding'));
    });

    screenshotTest('home (${viewport.name})', (tester) async {
      await start(tester, viewport);
      await takeScreenshot(tester, name('home'));
    });

    screenshotTest('home without answers (${viewport.name})', (tester) async {
      await start(tester, viewport, answered: false);
      await takeScreenshot(tester, name('home_empty'));
    });

    screenshotTest('load failure (${viewport.name})', (tester) async {
      await start(tester, viewport, loadFails: true);
      await takeScreenshot(tester, name('load_failure'));
    });

    screenshotTest('history (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openHistory();
      await takeScreenshot(tester, name('history'));
      await robot.openExamResult(savedExamStartedAt.microsecondsSinceEpoch);
      await takeScreenshot(tester, name('history_exam_result'));
    });

    screenshotTest('history answers (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openHistory();
      await robot.showAnswerHistory();
      await takeScreenshot(tester, name('history_answers'));
    });

    screenshotTest('history without simulacros (${viewport.name})', (
      tester,
    ) async {
      final robot = await start(tester, viewport, answered: false);
      await robot.openHistory();
      await takeScreenshot(tester, name('history_empty'));
    });

    screenshotTest('search (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openSearch();
      await takeScreenshot(tester, name('search'));
      // A long word of the first question, so every bank has results.
      final word = RegExp(
        r'[\p{L}]{6,}',
        unicode: true,
      ).firstMatch(catalog.questions.first.prompt)!.group(0)!;
      await robot.searchFor(word);
      await takeScreenshot(tester, name('search_results'));
      await robot.searchFor('zzzz');
      await takeScreenshot(tester, name('search_no_results'));
    });

    screenshotTest('settings (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openSettings();
      await takeScreenshot(tester, name('settings'));
      await robot.requestProgressReset();
      await takeScreenshot(tester, name('settings_reset_dialog'));
    });

    if (configuration.questionCredits != null) {
      screenshotTest('question credits (${viewport.name})', (tester) async {
        final robot = await start(tester, viewport);
        await robot.openSettings();
        await robot.openQuestionCredits();
        await takeScreenshot(tester, name('settings_question_credits'));
      });
    }

    screenshotTest('practice (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openPendingPractice();
      await takeScreenshot(tester, name('practice'));
      await robot.answer(wrongOptionFor(firstPendingQuestion()));
      await takeScreenshot(tester, name('practice_wrong'));
      await robot.scroll(600);
      await takeScreenshot(tester, name('practice_wrong_feedback'));
    });

    screenshotTest('practice, right answer (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openPendingPractice();
      await robot.answer(firstPendingQuestion().correctOption);
      await takeScreenshot(tester, name('practice_right'));
    });

    screenshotTest('exam (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport, answered: false);
      await robot.openExam();
      await takeScreenshot(tester, name('exam'));
      await robot.openQuestionNavigator();
      await takeScreenshot(tester, name('exam_navigator'));
      await robot.closeQuestionNavigator();
      await robot.answer(QuestionOption.a);
      await takeScreenshot(tester, name('exam_answered'));
      await robot.requestExit();
      await takeScreenshot(tester, name('exam_exit_dialog'));
      await robot.cancelDialog();
    });

    screenshotTest('exam summary (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport, answered: false);
      await robot.openExam();
      await robot.answer(QuestionOption.a);
      await robot.openQuestionNavigator();
      await robot.openQuestion(configuration.mainExam.questionCount);
      await robot.answer(QuestionOption.b);
      await robot.continueSession();
      await takeScreenshot(tester, name('exam_summary'));
    });
  }
}
