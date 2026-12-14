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
    await _tapKey(OnboardingView.startButtonKey);
  }

  /// Taps next until the last onboarding page, the answer-shuffle choice.
  Future<void> goToLastOnboardingPage() async {
    while (_exists(OnboardingView.nextButtonKey)) {
      await nextOnboardingPage();
    }
  }

  /// Goes to the next onboarding page.
  Future<void> nextOnboardingPage() => _tapKey(OnboardingView.nextButtonKey);

  /// On the last onboarding page, turns answer shuffling on or off.
  Future<void> setOnboardingAnswerShuffle({required bool enabled}) async {
    final row = find.byKey(OnboardingAnswerShuffleSwitch.switchKey);
    final value = tester
        .widget<AppSwitch>(
          find.descendant(of: row, matching: find.byType(AppSwitch)),
        )
        .value;
    if (value != enabled) {
      await _tap(row);
    }
  }

  Future<void> skipOnboarding() => _tapKey(OnboardingView.skipButtonKey);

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
  Future<void> openPendingSectionSelection() =>
      _tapKey(HomeProgressSummary.unansweredStatKey);

  /// Taps review practice on home, which asks for a section when the bank
  /// has several.
  Future<void> openReviewSectionSelection() =>
      _tapKey(HomeProgressSummary.incorrectStatKey);

  /// Whether the page on top asks which section to practice.
  bool get isChoosingSection => _exists(SectionSelectionView.rowKey(null));

  /// Chooses [section] to practice, or every section when null.
  Future<void> chooseSection(String? section) =>
      _tapKey(SectionSelectionView.rowKey(section));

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
  Future<void> openSimulacroSetup() =>
      _tapKey(HomeProgressSummary.startSimulacroButtonKey);

  /// Chooses the option [optionId] (an exam or preset id, or
  /// `all-matches`) in the open simulacro setup.
  Future<void> chooseSimulacroOption(String optionId) =>
      _tapKey(ExamSetupPage.optionKey(optionId));

  /// Starts the simulacro chosen in the open setup.
  Future<void> startSimulacro() => _tapKey(ExamSetupPage.startButtonKey);

  /// Opens the preset editor from the open simulacro setup.
  Future<void> createPresetFromSimulacroSetup() =>
      _tapKey(ExamSetupPage.newPresetButtonKey);

  /// Opens the simulacro setup with every match of the open search.
  Future<void> startSimulacroFromSearch() =>
      _tapKey(QuestionSearchView.simulacroButtonKey);

  /// Opens the simulacro presets from the open settings.
  Future<void> openExamPresets() => _tapKey(SettingsPage.examPresetsTileKey);

  /// Opens the preset [presetId] from the open presets list.
  Future<void> openExamPreset(String presetId) =>
      _tapKey(ExamPresetsPage.presetKey(presetId));

  /// Opens the editor for a new preset from the open presets list.
  Future<void> createExamPreset() => _tapKey(ExamPresetsPage.newButtonKey);

  /// Fills the open preset editor and saves it. Fields left null keep their
  /// value.
  Future<void> savePreset({
    String? name,
    int? questionCount,
    bool? immediateFeedback,
    bool? termDefinitions,
  }) async {
    if (name != null) {
      final field = find.byKey(ExamPresetEditorPage.nameFieldKey);
      await _showAboveInEditor(field);
      await tester.enterText(field, name);
    }
    if (questionCount != null) {
      await _tapInEditor(ExamPresetEditorPage.questionCountRowKey);
      await tester.enterText(
        find.byKey(ExamPresetEditorPage.questionCountFieldKey),
        '$questionCount',
      );
      await _tapKey(ExamPresetEditorPage.sheetDoneButtonKey);
    }
    if (immediateFeedback != null) {
      await _tapInEditor(ExamPresetEditorPage.feedbackRowKey);
      await _tapKey(
        ExamPresetEditorPage.feedbackOptionKey(immediate: immediateFeedback),
      );
      await _tapKey(ExamPresetEditorPage.sheetDoneButtonKey);
    }
    if (termDefinitions != null) {
      await _setEditorSwitch(
        ExamPresetEditorPage.termDefinitionsSwitchKey,
        termDefinitions,
      );
    }
    await tester.pumpAndSettle();
    await _tapInEditor(ExamPresetEditorPage.saveButtonKey);
  }

  /// Turns the switch of the editor's row [key] on or off.
  Future<void> _setEditorSwitch(Key key, bool value) async {
    final row = find.byKey(key);
    await _showAboveInEditor(row);
    final current = tester
        .widget<AppSwitch>(
          find.descendant(of: row, matching: find.byType(AppSwitch)),
        )
        .value;
    if (current != value) {
      await _tap(row);
    }
  }

  /// In the open preset editor, opens the sheet with the number of
  /// questions.
  Future<void> openPresetQuestionCount() =>
      _tapInEditor(ExamPresetEditorPage.questionCountRowKey);

  /// In the open preset editor, chooses which questions come out in their
  /// sheet, then closes it.
  Future<void> choosePresetDraw(ExamDraw draw) async {
    await _tapInEditor(ExamPresetEditorPage.drawRowKey);
    await _tapKey(ExamPresetEditorPage.drawOptionKey(draw));
    await _tapKey(ExamPresetEditorPage.sheetDoneButtonKey);
  }

  /// In the open preset editor, opens the points sheet and taps the stepper
  /// of [field] [taps] times: up when positive, down when negative. Then
  /// closes it.
  Future<void> changePresetPoints(ExamScoringField field, int taps) async {
    await _tapInEditor(ExamPresetEditorPage.scoringRowKey);
    final row = find.byKey(ExamScoringSheet.rowKey(field));
    final button = find.descendant(
      of: row,
      matching: find.byIcon(taps > 0 ? Icons.add : Icons.remove),
    );
    for (var tap = 0; tap < taps.abs(); tap += 1) {
      await tester.tap(button);
      await tester.pump();
    }
    await _tapKey(ExamScoringSheet.doneButtonKey);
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

  Future<void> openHistory() => _tapKey(HomeView.historyButtonKey);

  Future<void> openSearch() => _tapKey(HomeProgressSummary.searchButtonKey);

  /// Types [text] in the open search and waits for its results, past the
  /// pause the search waits for while typing.
  Future<void> searchFor(String text) async {
    await tester.enterText(find.byKey(QuestionSearchView.searchFieldKey), text);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// From settings, opens the glossary, shown when the bank has terms.
  Future<void> openGlossary() => _tapKey(SettingsPage.glossaryTileKey);

  /// Types [text] in the glossary's search field and waits for its results,
  /// past the pause the search waits for while typing.
  Future<void> searchGlossary(String text) async {
    await tester.enterText(find.byKey(GlossaryView.searchFieldKey), text);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// Opens the search result for the question with [questionCode].
  Future<void> openSearchResult(String questionCode) async {
    final result = find.byKey(QuestionSearchResultTile.resultKey(questionCode));
    if (result.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        result,
        200,
        scrollable: find.descendant(
          of: find.byKey(QuestionSearchView.resultsKey),
          matching: find.byType(Scrollable),
        ),
      );
    }
    await _tap(result);
  }

  /// Shows the answers tab of the open history.
  Future<void> showAnswerHistory() => _tapKey(HistoryView.answersTabKey);

  /// Types [text] in the search of the answers tab and waits for its answers,
  /// past the pause the search waits for while typing.
  Future<void> searchAnswerHistory(String text) async {
    await tester.enterText(find.byKey(AnswerHistoryView.searchFieldKey), text);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// Empties the search of the answers tab with its clear button.
  Future<void> clearAnswerHistorySearch() =>
      _tapKey(AnswerHistoryView.searchClearButtonKey);

  /// Shows only the wrong answers in the answers tab, or all of them again.
  Future<void> toggleOnlyIncorrectAnswers() =>
      _tapKey(AnswerHistoryList.onlyIncorrectFilterKey);

  /// Shows the simulacros tab of the open history, where it opens.
  Future<void> showExamHistory() => _tapKey(HistoryView.examsTabKey);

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
      _tapKey(ExamHistoryTile.resultKey(examResultId));

  /// From an open simulacro result, opens the settings it followed.
  Future<void> openExamResultSettings() =>
      _tapKey(PracticeSummaryPage.settingsButtonKey);

  Future<void> openSettings() => _tapKey(HomeView.settingsButtonKey);

  /// Opens the question credits from the open settings, in their last
  /// section, below the fold on a phone.
  Future<void> openQuestionCredits() async {
    final tile = find.byKey(SettingsPage.questionCreditsTileKey);
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await _tapKey(SettingsPage.questionCreditsTileKey);
  }

  /// Answers the current question with [option], identified by its canonical
  /// letter, not by where it is shown.
  Future<void> answer(QuestionOption option) =>
      _tapKey(PracticeQuestionPanel.answerKey(option));

  /// Next, finish or restart, whichever the footer offers.
  Future<void> continueSession() => _tapKey(PracticeSessionFooter.nextKey);

  Future<void> previousQuestion() => _tapKey(PracticeSessionFooter.previousKey);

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
      _tapKey(QuestionNavigationDrawer.tileKey(number));

  Future<void> closeQuestionNavigator() => _tap(find.byTooltip('Cancelar'));

  /// Asks to leave an exam. A dialog asks to pause or discard it once a
  /// question has an answer.
  Future<void> requestExit() => _tapKey(ExitPracticeIconButton.exitButtonKey);

  /// Leaves the simulacro, keeping it to continue later.
  Future<void> pauseSimulacro() async {
    await requestExit();
    await _tapKey(ExitPracticeIconButton.pauseButtonKey);
  }

  /// Leaves the simulacro for good.
  Future<void> discardSimulacroOnExit() async {
    await requestExit();
    await _tapKey(ExitPracticeIconButton.discardButtonKey);
  }

  /// Continues the simulacro in progress from its card (home, setup or
  /// history).
  Future<void> resumePendingSimulacro() =>
      _tapOnTopPage(PendingExamAttemptCard.resumeButtonKey);

  /// Discards the simulacro in progress from its card, confirming it.
  Future<void> discardPendingSimulacro() async {
    await _tapOnTopPage(PendingExamAttemptCard.discardButtonKey);
    await _tapKey(PendingExamAttemptCard.confirmDiscardButtonKey);
  }

  /// Confirms discarding the simulacro in progress to start another.
  Future<void> confirmReplacingPendingSimulacro() =>
      _tapKey(PendingExamAttemptCard.confirmReplaceButtonKey);

  Future<void> cancelDialog() => _tap(find.text('Cancelar'));

  /// Tries again after a page failed to load.
  Future<void> retry() => _tap(find.text('Reintentar'));

  /// Taps [words] in the question's prompt, a glossary term, to open its
  /// definition.
  Future<void> openGlossaryTerm(String words) async {
    await tester.tapOnText(find.textRange.ofSubstring(words));
    await tester.pumpAndSettle();
  }

  Future<void> requestProgressReset() =>
      _tapKey(SettingsPage.resetProgressTileKey);

  /// Confirms the progress reset that [requestProgressReset] asked about.
  Future<void> confirmProgressReset() =>
      _tapKey(SettingsPage.confirmResetProgressButtonKey);

  /// From the open settings, shows the onboarding again.
  Future<void> replayOnboarding() =>
      _tapKey(SettingsPage.replayOnboardingTileKey);

  /// Leaves the current page with its back button.
  Future<void> back() => _tap(find.byType(BackButton));

  /// Scrolls the first scrollable down by [distance] logical pixels.
  Future<void> scroll(double distance) async {
    await tester.drag(find.byType(Scrollable).first, Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  bool _exists(Key key) => find.byKey(key).evaluate().isNotEmpty;

  Future<void> _tapKey(Key key) => _tap(find.byKey(key));

  /// Taps [key] on the page on top: home, below it, may show the same card.
  ///
  /// The card is always at the top of its page, so it skips
  /// `ensureVisible`, which would also scroll the history's tabs sideways.
  Future<void> _tapOnTopPage(Key key) async {
    await tester.tap(find.byKey(key).hitTestable().first);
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
