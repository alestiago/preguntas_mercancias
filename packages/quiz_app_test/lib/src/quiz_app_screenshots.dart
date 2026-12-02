import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'fakes/fake_question_progress_store.dart';
import 'fakes/fake_settings_store.dart';
import 'quiz_app_robot.dart';

/// Takes the same screenshots of every app: each journey at each
/// [TestViewport], with the app's real questions.
///
/// Call it from an app's `test_screenshots/screenshots_test.dart`, and run it
/// with `tool/screenshots.sh`. The data is fixed (the same answers, times and
/// exam draw), so a difference between two runs is a difference in the app.
void runQuizAppScreenshots(QuizAppConfiguration configuration) {
  late QuestionCatalog catalog;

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
    final progressStore = FakeQuestionProgressStore();
    final settingsStore = FakeSettingsStore(
      answerShuffleEnabled: false,
      onboardingCompleted: onboarded,
    );
    addTearDown(progressStore.close);
    addTearDown(settingsStore.close);
    if (answered) {
      // The first question answered correctly, the second one not.
      for (final (index, question) in catalog.questions.take(2).indexed) {
        await progressStore.recordAnswer(
          QuestionAnswerRecord(
            questionCode: question.code,
            section: question.section,
            selectedOption: index == 0
                ? question.correctOption
                : QuestionOption.values.firstWhere(
                    (option) => option != question.correctOption,
                  ),
            correctOption: question.correctOption,
            answeredAt: DateTime(2026, 5, 1, 10 + index),
          ),
        );
      }
    }

    await tester.pumpWidget(
      QuizApp(
        configuration: configuration,
        dependencies: AppDependencies(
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

  QuestionOption wrongOptionOf(Question question) => QuestionOption.values
      .firstWhere((option) => option != question.correctOption);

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
    });

    screenshotTest('settings (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openSettings();
      await takeScreenshot(tester, name('settings'));
      await robot.requestProgressReset();
      await takeScreenshot(tester, name('settings_reset_dialog'));
    });

    screenshotTest('practice (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openPendingPractice();
      await takeScreenshot(tester, name('practice'));
      await robot.answer(wrongOptionOf(firstPendingQuestion()));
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
