import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'fakes/fake_exam_preset_store.dart';
import 'fakes/fake_question_progress_store.dart';
import 'fakes/fake_settings_store.dart';
import 'fixtures/quiz_app_fixtures.dart';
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
  late Glossary glossary;
  final savedExamStartedAt = DateTime(2026, 5, 1, 9);

  setUpAll(() async {
    await loadAppFonts();
    catalog = await loadQuestionCatalogFrom(configuration.questionBank)();
    glossary = await loadGlossaryFrom(configuration.questionBank)();
  });

  Future<QuizAppRobot> start(
    WidgetTester tester,
    TestViewport viewport, {
    bool answered = true,
    bool onboarded = true,
    bool loadFails = false,
    bool paused = false,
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
                : QuizAppFixtures.wrongOptionFor(question),
            correctOption: question.correctOption,
            answeredAt: DateTime(2026, 5, 1, 10 + index),
          ),
        );
      }
      // Three simulacros, so the history shows a trend: 25 %, 50 %, 33 %.
      for (final (daysBefore, questionCount) in [(2, 4), (1, 2), (0, 3)]) {
        await QuizAppFixtures.saveExamResult(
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
                : QuizAppFixtures.wrongOptionFor(question),
            correctOption: question.correctOption,
            answeredAt: savedExamStartedAt.add(Duration(minutes: 5 + index)),
            examSessionId: savedExamStartedAt.microsecondsSinceEpoch,
          ),
        );
      }
    }

    if (paused) {
      // A simulacro of the main exam paused at its thirteenth question.
      progressStore.examAttempt = QuizAppFixtures.examAttempt(
        catalog.questions.take(configuration.mainExam.questionCount).toList(),
        examId: configuration.mainExam.id,
        answeredCount: 12,
        currentPosition: 12,
      );
    }

    await tester.pumpWidget(
      QuizApp(
        configuration: configuration,
        dependencies: testAppDependencies(
          questionProgressStore: progressStore,
          examPresetStore: FakeExamPresetStore.closedAfterTest(
            defaultPresets: configuration.questionBank.defaultExamPresets,
          ),
          settingsStore: settingsStore,
          loadQuestionCatalog: () async =>
              loadFails ? throw StateError('Load failed.') : catalog,
          loadGlossary: () async => glossary,
          random: Random(0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return QuizAppRobot(tester);
  }

  /// A long word of the first question, so every bank has search results.
  String firstLongWord() => RegExp(
    r'[\p{L}]{6,}',
    unicode: true,
  ).firstMatch(catalog.questions.first.prompt)!.group(0)!;

  /// A question that is not answered yet, to answer it in a screenshot.
  Question firstPendingQuestion() => catalog.questions[2];

  for (final viewport in TestViewport.all) {
    String name(String journey) => '${journey}_${viewport.name}';

    screenshotTest('onboarding (${viewport.name})', (tester) async {
      await start(tester, viewport, onboarded: false);
      await takeScreenshot(tester, name('onboarding'));
    });

    screenshotTest('onboarding answer shuffle (${viewport.name})', (
      tester,
    ) async {
      final robot = await start(tester, viewport, onboarded: false);
      await robot.goToLastOnboardingPage();
      await takeScreenshot(tester, name('onboarding_answer_shuffle'));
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
      // The question answered wrongly, by its code.
      await robot.searchAnswerHistory(catalog.questions[1].code);
      await takeScreenshot(tester, name('history_answers_search'));
    });

    screenshotTest('history without simulacros (${viewport.name})', (
      tester,
    ) async {
      final robot = await start(tester, viewport, answered: false);
      await robot.openHistory();
      await takeScreenshot(tester, name('history_empty'));
    });

    screenshotTest('paused simulacro (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport, paused: true);
      await takeScreenshot(tester, name('home_paused_simulacro'));
      await robot.openHistory();
      await takeScreenshot(tester, name('history_in_progress'));
      await robot.resumePendingSimulacro();
      await takeScreenshot(tester, name('exam_resumed'));
    });

    screenshotTest('simulacro setup (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openSimulacroSetup();
      await takeScreenshot(tester, name('simulacro_setup'));
      await robot.createPresetFromSimulacroSetup();
      await takeScreenshot(tester, name('simulacro_setup_new_preset'));
    });

    screenshotTest('simulacro from a search (${viewport.name})', (
      tester,
    ) async {
      final robot = await start(tester, viewport);
      await robot.openSearch();
      await robot.searchFor(firstLongWord());
      await robot.startSimulacroFromSearch();
      await takeScreenshot(tester, name('simulacro_setup_search'));
    });

    screenshotTest('simulacro presets (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openSettings();
      await robot.openExamPresets();
      await takeScreenshot(tester, name('settings_exam_presets'));
      final firstPreset =
          configuration.questionBank.defaultExamPresets.firstOrNull;
      if (firstPreset != null) {
        await robot.openExamPreset(firstPreset.id);
        await takeScreenshot(tester, name('settings_exam_preset_editor'));
      }
    });

    screenshotTest('search (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openSearch();
      await takeScreenshot(tester, name('search'));
      await robot.searchFor(firstLongWord());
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

    if (configuration.questionBank.hasGlossary) {
      screenshotTest('glossary (${viewport.name})', (tester) async {
        final robot = await start(tester, viewport);
        await robot.openSettings();
        await robot.openGlossary();
        await takeScreenshot(tester, name('glossary'));
        await robot.searchGlossary(glossary.terms.first.term);
        await takeScreenshot(tester, name('glossary_search'));
      });
    }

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
      await robot.openPendingSectionSelection();
      if (robot.isChoosingSection) {
        await takeScreenshot(tester, name('section_selection'));
        await robot.chooseSection(firstPendingQuestion().section);
      }
      await takeScreenshot(tester, name('practice'));
      await robot.answer(
        QuizAppFixtures.wrongOptionFor(firstPendingQuestion()),
      );
      await takeScreenshot(tester, name('practice_wrong'));
      await robot.scroll(600);
      await takeScreenshot(tester, name('practice_wrong_feedback'));
    });

    screenshotTest('practice, right answer (${viewport.name})', (tester) async {
      final robot = await start(tester, viewport);
      await robot.openPendingPractice(section: firstPendingQuestion().section);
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
