import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// Moves through the app the way a user does. Each step taps, then waits for
/// the app to settle.
///
/// Prefer it to finding keys in each test, so a renamed key breaks one place.
final class QuizAppRobot {
  QuizAppRobot(this.tester);

  final WidgetTester tester;

  /// Goes through every onboarding page and starts. On the last page, it
  /// picks [answerShuffleEnabled] when given, and otherwise leaves the
  /// answer-shuffle choice as it is.
  Future<void> finishOnboarding({bool? answerShuffleEnabled}) async {
    await goToLastOnboardingPage();
    if (answerShuffleEnabled != null) {
      await setOnboardingAnswerShuffle(enabled: answerShuffleEnabled);
    }
    await _tapKey('onboarding-start-button');
  }

  /// Taps next until the last onboarding page, the answer-shuffle choice.
  Future<void> goToLastOnboardingPage() async {
    while (_exists('onboarding-next-button')) {
      await nextOnboardingPage();
    }
  }

  /// Goes to the next onboarding page.
  Future<void> nextOnboardingPage() => _tapKey('onboarding-next-button');

  /// On the last onboarding page, turns answer shuffling on or off.
  Future<void> setOnboardingAnswerShuffle({required bool enabled}) async {
    final row = find.byKey(const ValueKey('onboarding-answer-shuffle-switch'));
    final value = tester
        .widget<AppSwitch>(
          find.descendant(of: row, matching: find.byType(AppSwitch)),
        )
        .value;
    if (value != enabled) {
      await _tap(row);
    }
  }

  Future<void> skipOnboarding() => _tapKey('onboarding-skip-button');

  /// Starts pending practice from home. When the bank has several sections,
  /// it chooses [section], or every section when null.
  Future<void> openPendingPractice({String? section}) async {
    await openPendingSectionSelection();
    await _chooseSectionWhenAsked(section);
  }

  /// Starts review practice from home. When the bank has several sections, it
  /// chooses [section], or every section when null.
  Future<void> openReviewPractice({String? section}) async {
    await openReviewSectionSelection();
    await _chooseSectionWhenAsked(section);
  }

  /// Taps pending practice on home, which asks for a section when the bank
  /// has several.
  Future<void> openPendingSectionSelection() => _tapKey('home-unanswered-stat');

  /// Taps review practice on home, which asks for a section when the bank
  /// has several.
  Future<void> openReviewSectionSelection() => _tapKey('home-incorrect-stat');

  /// Whether the page on top asks which section to practice.
  bool get isChoosingSection => _exists('section-selection-all');

  /// Chooses [section] to practice, or every section when null.
  Future<void> chooseSection(String? section) => _tapKey(
    section == null ? 'section-selection-all' : 'section-selection-$section',
  );

  Future<void> _chooseSectionWhenAsked(String? section) async {
    if (isChoosingSection) {
      await chooseSection(section);
    }
  }

  /// Starts a simulacro from home, with the option the setup selects (the
  /// official exam unless another was started last).
  Future<void> openExam() async {
    await openSimulacroSetup();
    await startSimulacro();
  }

  /// Opens the simulacro setup from home.
  Future<void> openSimulacroSetup() => _tapKey('start-simulacro-button');

  /// Chooses the option [optionId] (an exam or preset id, or
  /// `all-matches`) in the open simulacro setup.
  Future<void> chooseSimulacroOption(String optionId) =>
      _tapKey('simulacro-option-$optionId');

  /// Starts the simulacro chosen in the open setup.
  Future<void> startSimulacro() => _tapKey('simulacro-setup-start-button');

  /// Opens the preset editor from the open simulacro setup.
  Future<void> createPresetFromSimulacroSetup() =>
      _tapKey('simulacro-setup-new-preset-button');

  /// Opens the simulacro setup with every match of the open search.
  Future<void> startSimulacroFromSearch() =>
      _tapKey('question-search-simulacro-button');

  /// Opens the simulacro presets from the open settings.
  Future<void> openExamPresets() => _tapKey('exam-presets-tile');

  /// Opens the preset [presetId] from the open presets list.
  Future<void> openExamPreset(String presetId) =>
      _tapKey('exam-preset-$presetId');

  /// Opens the editor for a new preset from the open presets list.
  Future<void> createExamPreset() => _tapKey('exam-presets-new-button');

  /// Fills the open preset editor and saves it. Fields left null keep their
  /// value.
  Future<void> savePreset({
    String? name,
    int? questionCount,
    bool? immediateFeedback,
  }) async {
    if (name != null) {
      final field = find.byKey(const ValueKey('exam-preset-name-field'));
      await _showAboveInEditor(field);
      await tester.enterText(field, name);
    }
    if (questionCount != null) {
      final field = find.byKey(
        const ValueKey('exam-preset-question-count-field'),
      );
      await _showAboveInEditor(field);
      await tester.enterText(field, '$questionCount');
    }
    if (immediateFeedback != null) {
      final feedbackSwitch = find.byKey(
        const ValueKey('exam-preset-feedback-switch'),
      );
      await _showAboveInEditor(feedbackSwitch);
      final feedbackValue = tester
          .widget<AppSwitch>(
            find.descendant(
              of: feedbackSwitch,
              matching: find.byType(AppSwitch),
            ),
          )
          .value;
      if (feedbackValue != immediateFeedback) {
        await _tap(feedbackSwitch);
      }
    }
    await tester.pumpAndSettle();
    await _tapInEditor(const ValueKey('exam-preset-save-button'));
  }

  /// In the open preset editor, chooses which questions come out, by the
  /// label of its segment, such as "Fallos".
  Future<void> choosePresetDraw(String label) => _tapInEditor(
    find.descendant(
      of: find.byKey(const ValueKey('exam-preset-draw-control')),
      matching: find.text(label),
    ),
  );

  /// In the open preset editor, opens the points sheet from the box of
  /// [field] ("correct", "incorrect" or "unanswered") and taps its stepper
  /// [taps] times: up when positive, down when negative. Then closes it.
  Future<void> changePresetPoints(String field, int taps) async {
    await _tapInEditor(ValueKey('exam-preset-$field-points'));
    final row = find.byKey(ValueKey('exam-scoring-sheet-$field'));
    final button = find.descendant(
      of: row,
      matching: find.byIcon(taps > 0 ? Icons.add : Icons.remove),
    );
    for (var tap = 0; tap < taps.abs(); tap += 1) {
      await tester.tap(button);
      await tester.pump();
    }
    await _tapKey('exam-scoring-sheet-done');
  }

  /// Scrolls the editor back up to [finder], when it scrolled away.
  Future<void> _showAboveInEditor(Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  /// Taps [target], a key or a finder, in the editor's list, which builds
  /// only what is on screen and holds text fields, scrollable themselves.
  Future<void> _tapInEditor(Object target) async {
    final finder = target is Key ? find.byKey(target) : target as Finder;
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openHistory() => _tapKey('answer-history-button');

  Future<void> openSearch() => _tapKey('question-search-button');

  /// Types [text] in the open search and waits for its results, past the
  /// pause the search waits for while typing.
  Future<void> searchFor(String text) async {
    await tester.enterText(
      find.byKey(const ValueKey('question-search-field')),
      text,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// From settings, opens the glossary, shown when the bank has terms.
  Future<void> openGlossary() => _tapKey('glossary-tile');

  /// Types [text] in the glossary's search field and waits for its results,
  /// past the pause the search waits for while typing.
  Future<void> searchGlossary(String text) async {
    await tester.enterText(
      find.byKey(const ValueKey('glossary-search-field')),
      text,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// Opens the search result for the question with [questionCode].
  Future<void> openSearchResult(String questionCode) async {
    final result = find.byKey(ValueKey('question-search-result-$questionCode'));
    if (result.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        result,
        200,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('question-search-results')),
          matching: find.byType(Scrollable),
        ),
      );
    }
    await _tap(result);
  }

  /// Shows the answers tab of the open history.
  Future<void> showAnswerHistory() => _tapKey('history-answers-tab');

  /// Types [text] in the search of the answers tab and waits for its answers,
  /// past the pause the search waits for while typing.
  Future<void> searchAnswerHistory(String text) async {
    await tester.enterText(
      find.byKey(const ValueKey('answer-history-search-field')),
      text,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// Empties the search of the answers tab with its clear button.
  Future<void> clearAnswerHistorySearch() =>
      _tapKey('answer-history-search-clear');

  /// Shows only the wrong answers in the answers tab, or all of them again.
  Future<void> toggleOnlyIncorrectAnswers() =>
      _tapKey('answer-history-only-incorrect-filter');

  /// Shows the simulacros tab of the open history, where it opens.
  Future<void> showExamHistory() => _tapKey('history-exams-tab');

  /// Leaves a simulacro summary with its bottom button ("Volver al inicio" or
  /// "Volver al historial"), scrolling down to it first.
  ///
  /// The summary builds lazily, so the button may not exist until it scrolls
  /// into view: it looks for any of them.
  Future<void> leaveSummary() async {
    final keys = PracticeSummaryReturnDestination.values
        .map(PracticeSummaryPage.returnButtonKey)
        .toSet();
    final button = find.byWidgetPredicate(
      (widget) => keys.contains(widget.key),
    );
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await _tap(button);
  }

  /// Reviews the missed questions from a simulacro summary.
  Future<void> reviewMistakes() =>
      _tapSummaryAction(PracticeSummaryPage.reviewMistakesButtonKey);

  /// Retakes the exam from a simulacro summary.
  Future<void> retakeExam() =>
      _tapSummaryAction(PracticeSummaryPage.retakeExamButtonKey);

  Future<void> _tapSummaryAction(Key key) async {
    final button = find.byKey(key);
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await _tap(button);
  }

  /// Opens the saved simulacro [examResultId] from the simulacros tab.
  Future<void> openExamResult(int examResultId) =>
      _tapKey('exam-history-result-$examResultId');

  /// From an open simulacro result, opens the settings it followed.
  Future<void> openExamResultSettings() =>
      _tap(find.byKey(PracticeSummaryPage.settingsButtonKey));

  Future<void> openSettings() => _tapKey('settings-button');

  /// Opens the question credits from the open settings.
  Future<void> openQuestionCredits() => _tapKey('question-credits-tile');

  /// Answers the current question with [option], identified by its canonical
  /// letter, not by where it is shown.
  Future<void> answer(QuestionOption option) =>
      _tap(find.byKey(PracticeQuestionPanel.answerKey(option)));

  /// Next, finish or restart, whichever the footer offers.
  Future<void> continueSession() =>
      _tap(find.byKey(PracticeSessionFooter.nextKey));

  Future<void> previousQuestion() =>
      _tap(find.byKey(PracticeSessionFooter.previousKey));

  /// Opens the question list of an exam, from the header or the app bar.
  Future<void> openQuestionNavigator() async {
    final header = find.byKey(PracticeQuestionHeader.navigatorButtonKey);
    await _tap(
      header.evaluate().isNotEmpty
          ? header
          : find.byKey(PracticePageAppBar.navigatorButtonKey),
    );
  }

  /// Jumps to question [number] (from 1) from the open question list.
  Future<void> openQuestion(int number) =>
      _tap(find.byKey(QuestionNavigationDrawer.tileKey(number)));

  Future<void> closeQuestionNavigator() => _tap(find.byTooltip('Cancelar'));

  /// Asks to leave an exam. A dialog asks to pause or discard it once a
  /// question has an answer.
  Future<void> requestExit() =>
      _tap(find.byKey(ExitPracticeIconButton.exitButtonKey));

  /// Leaves the simulacro, keeping it to continue later.
  Future<void> pauseSimulacro() async {
    await requestExit();
    await _tap(find.byKey(ExitPracticeIconButton.pauseButtonKey));
  }

  /// Leaves the simulacro for good.
  Future<void> discardSimulacroOnExit() async {
    await requestExit();
    await _tap(find.byKey(ExitPracticeIconButton.discardButtonKey));
  }

  /// Continues the simulacro in progress from its card (home, setup or
  /// history).
  Future<void> resumePendingSimulacro() =>
      _tapOnTopPage('pending-simulacro-resume-button');

  /// Discards the simulacro in progress from its card, confirming it.
  Future<void> discardPendingSimulacro() async {
    await _tapOnTopPage('pending-simulacro-discard-button');
    await _tapKey('confirm-discard-pending-simulacro-button');
  }

  /// Confirms discarding the simulacro in progress to start another.
  Future<void> confirmReplacingPendingSimulacro() =>
      _tapKey('confirm-replace-pending-simulacro-button');

  Future<void> cancelDialog() => _tap(find.text('Cancelar'));

  /// Tries again after a page failed to load.
  Future<void> retry() => _tap(find.text('Reintentar'));

  /// Taps [words] in the question's prompt, a glossary term, to open its
  /// definition.
  Future<void> openGlossaryTerm(String words) async {
    await tester.tapOnText(find.textRange.ofSubstring(words));
    await tester.pumpAndSettle();
  }

  Future<void> requestProgressReset() => _tapKey('reset-progress-tile');

  /// Confirms the progress reset that [requestProgressReset] asked about.
  Future<void> confirmProgressReset() =>
      _tapKey('confirm-reset-progress-button');

  /// From the open settings, shows the onboarding again.
  Future<void> replayOnboarding() => _tapKey('replay-onboarding-tile');

  /// Leaves the current page with its back button.
  Future<void> back() => _tap(find.byType(BackButton));

  /// Scrolls the first scrollable down by [distance] logical pixels.
  Future<void> scroll(double distance) async {
    await tester.drag(find.byType(Scrollable).first, Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  bool _exists(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> _tapKey(String key) => _tap(find.byKey(ValueKey(key)));

  /// Taps [key] on the page on top: home, below it, may show the same card.
  ///
  /// The card is always at the top of its page, so it skips
  /// `ensureVisible`, which would also scroll the history's tabs sideways.
  Future<void> _tapOnTopPage(String key) async {
    await tester.tap(find.byKey(ValueKey(key)).hitTestable().first);
    await tester.pumpAndSettle();
  }

  Future<void> _tap(Finder finder) async {
    if (finder.evaluate().isEmpty) {
      // Lazily built lists only build what is on screen.
      await tester.scrollUntilVisible(finder, 200);
    }
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }
}
