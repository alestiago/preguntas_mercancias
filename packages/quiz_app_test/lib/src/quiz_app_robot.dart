import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// Moves through the app the way a user does. Each step taps, then waits for
/// the app to settle.
///
/// Prefer it to finding keys in each test, so a renamed key breaks one place.
final class QuizAppRobot {
  QuizAppRobot(this.tester);

  final WidgetTester tester;

  Future<void> finishOnboarding() async {
    while (_exists('onboarding-next-button')) {
      await _tapKey('onboarding-next-button');
    }
    await _tapKey('onboarding-start-button');
  }

  Future<void> skipOnboarding() => _tapKey('onboarding-skip-button');

  Future<void> openPendingPractice() => _tapKey('home-unanswered-stat');

  Future<void> openReviewPractice() => _tapKey('home-incorrect-stat');

  Future<void> openExam() => _tapKey('start-simulacro-button');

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

  /// Shows the simulacros tab of the open history, where it opens.
  Future<void> showExamHistory() => _tapKey('history-exams-tab');

  /// Leaves a simulacro summary with its bottom button ("Volver al inicio" or
  /// "Volver al historial"), scrolling down to it first.
  Future<void> leaveSummary() async {
    final button = find.byKey(
      ValueKey(
        _exists('back-to-home-button')
            ? 'back-to-home-button'
            : 'back-to-answer-history-button',
      ),
    );
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await _tap(button);
  }

  /// Reviews the missed questions from a simulacro summary.
  Future<void> reviewMistakes() => _tapSummaryAction('review-mistakes-button');

  /// Retakes the exam from a simulacro summary.
  Future<void> retakeExam() => _tapSummaryAction('retake-exam-button');

  Future<void> _tapSummaryAction(String key) async {
    final button = find.byKey(ValueKey(key));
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

  Future<void> openSettings() => _tapKey('settings-button');

  /// Opens the question credits from the open settings.
  Future<void> openQuestionCredits() => _tapKey('question-credits-tile');

  /// Answers the current question with [option], identified by its canonical
  /// letter, not by where it is shown.
  Future<void> answer(QuestionOption option) =>
      _tapKey('answer-${option.code}');

  /// Next, finish or restart, whichever the footer offers.
  Future<void> continueSession() => _tapKey('next-question-button');

  Future<void> previousQuestion() => _tapKey('previous-question-button');

  /// Opens the question list of an exam, from the header or the app bar.
  Future<void> openQuestionNavigator() async {
    await _tapKey(
      _exists('question-navigation-open-button')
          ? 'question-navigation-open-button'
          : 'question-navigation-app-bar-button',
    );
  }

  /// Jumps to question [number] (from 1) from the open question list.
  Future<void> openQuestion(int number) =>
      _tapKey('question-navigation-tile-$number');

  Future<void> closeQuestionNavigator() => _tap(find.byTooltip('Cancelar'));

  /// Asks to leave an exam. A dialog asks to confirm once a question has an
  /// answer.
  Future<void> requestExit() => _tapKey('exit-practice-button');

  Future<void> cancelDialog() => _tap(find.text('Cancelar'));

  Future<void> requestProgressReset() => _tapKey('reset-progress-tile');

  /// Leaves the current page with its back button.
  Future<void> back() => _tap(find.byType(BackButton));

  /// Scrolls the first scrollable down by [distance] logical pixels.
  Future<void> scroll(double distance) async {
    await tester.drag(find.byType(Scrollable).first, Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  bool _exists(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> _tapKey(String key) => _tap(find.byKey(ValueKey(key)));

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
