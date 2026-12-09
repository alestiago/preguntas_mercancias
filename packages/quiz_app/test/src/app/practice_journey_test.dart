import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets('answers questions and updates home progress', (tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      questionProgressStore: progressStore,
    );

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(find.text('correctas de 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-unanswered-count')), findsOneWidget);
    expect(find.byKey(const ValueKey('start-practice-button')), findsNothing);

    await QuizAppRobot(tester).openPendingPractice();

    expect(find.text('Primera pregunta'), findsOneWidget);
    final answerButtons = _answerButtonsFinder();
    expect(answerButtons, findsNWidgets(4));
    for (final option in ['A', 'B', 'C', 'D']) {
      expect(
        find.descendant(of: answerButtons, matching: find.text(option)),
        findsOneWidget,
      );
    }

    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Incorrecta · Era la'), findsOneWidget);
    expect(find.text('0/1 (0%)'), findsOneWidget);

    final nextButton = find.byKey(const ValueKey('next-question-button'));
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('Segunda pregunta'), findsOneWidget);

    Navigator.of(tester.element(find.text('Segunda pregunta'))).pop();
    await tester.pumpAndSettle();
    // The section choice counts the answer at once.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('section-selection-all')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await QuizAppRobot(tester).back();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-incorrect-stat')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-unanswered-stat')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await QuizAppRobot(tester).openPendingPractice();
    await tester.tap(find.byKey(const ValueKey('answer-A')));
    await tester.pumpAndSettle();

    expect(find.text('Finalizar'), findsOneWidget);
    expect(find.text('1/1 (100%)'), findsOneWidget);
    // The icon says that the numbers count correct answers, not progress.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('score-pill')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    // A finished session goes back to the section choice, with nothing left.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('section-selection-all')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
    await QuizAppRobot(tester).back();

    expect(find.text('Tu progreso'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-correct-stat')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-incorrect-stat')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-unanswered-stat')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
  });
}

Finder _answerButtonsFinder() {
  return find.byWidgetPredicate((widget) {
    final key = widget.key;
    return widget is AppChoiceTile &&
        key is ValueKey<String> &&
        key.value.startsWith('answer-');
  });
}
