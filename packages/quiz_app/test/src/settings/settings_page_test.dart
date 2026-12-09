import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  testWidgets(
    'shows shuffle under its header, version in about, and resets progress',
    (tester) async {
      final [first, second] = QuizAppFixtures.questions();
      final progressStore = FakeQuestionProgressStore.closedAfterTest();
      final settingsStore = FakeSettingsStore.closedAfterTest(
        onboardingCompleted: true,
      );
      await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
      await progressStore.recordAnswer(
        QuizAppFixtures.answerRecord(second, correct: false),
      );

      await tester.pumpApp(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        questionProgressStore: progressStore,
        settingsStore: settingsStore,
      );

      expect(find.byKey(const ValueKey('settings-button')), findsOneWidget);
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

      final robot = QuizAppRobot(tester);
      await robot.openSettings();

      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Estudio'), findsOneWidget);
      expect(find.text('Información'), findsOneWidget);
      expect(
        find.text('Borra tus respuestas, estadísticas y simulacros.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reset-progress-tile')), findsOneWidget);
      expect(find.text('Versión'), findsOneWidget);
      expect(find.text('1.0.0+1'), findsOneWidget);
      expect(find.byKey(const ValueKey('question-credits-tile')), findsNothing);

      final shuffleSwitchFinder = find.byKey(
        const ValueKey('shuffle-answers-switch'),
      );
      expect(shuffleSwitchFinder, findsOneWidget);
      expect(
        tester
            .widget<AppSwitch>(
              find.descendant(
                of: shuffleSwitchFinder,
                matching: find.byType(AppSwitch),
              ),
            )
            .value,
        isTrue,
      );

      await tester.tap(shuffleSwitchFinder);
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<AppSwitch>(
              find.descendant(
                of: shuffleSwitchFinder,
                matching: find.byType(AppSwitch),
              ),
            )
            .value,
        isFalse,
      );
      expect(settingsStore.answerShuffleEnabled, isFalse);

      await tester.tap(find.text('Aleatorización inteligente de respuestas'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<AppSwitch>(
              find.descendant(
                of: shuffleSwitchFinder,
                matching: find.byType(AppSwitch),
              ),
            )
            .value,
        isTrue,
      );
      expect(settingsStore.answerShuffleEnabled, isTrue);

      await robot.requestProgressReset();

      expect(
        find.text(
          'Se borrarán tus respuestas, estadísticas y simulacros. Esta acción no se puede deshacer.',
        ),
        findsOneWidget,
      );

      await robot.confirmProgressReset();

      expect(find.text('Progreso reiniciado'), findsOneWidget);
      expect(progressStore.recordedAnswers, isEmpty);

      Navigator.of(tester.element(find.text('Ajustes'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Tu progreso'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-correct-stat')),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-incorrect-stat')),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('home-unanswered-stat')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('shows reset failures', (tester) async {
    final error = StateError('Clear failed.');
    final progressStore = _FailingClearProgressStore(error);
    addTearDown(progressStore.close);

    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      questionProgressStore: progressStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    await robot.requestProgressReset();
    await robot.confirmProgressReset();

    expect(find.text('No se pudo reiniciar el progreso.'), findsOneWidget);
    expect(progressStore.clearCallCount, 1);
  });
}

final class _FailingClearProgressStore extends FakeQuestionProgressStore {
  _FailingClearProgressStore(this.error);

  final Object error;
  int clearCallCount = 0;

  @override
  Future<void> clear() async {
    clearCallCount += 1;
    throw error;
  }
}
