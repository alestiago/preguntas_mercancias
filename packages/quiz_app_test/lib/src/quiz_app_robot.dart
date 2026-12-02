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

  Future<void> openSettings() => _tapKey('settings-button');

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
