import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  testWidgets(
    'shows shuffle under its header, version in about, and resets progress',
    (tester) async {
      final [first, second] = QuizAppFixtures.questions();
      final progressStore = FakeExamRepository.closedAfterTest();
      final studyProgress = FakeStudyProgressRepository.closedAfterTest();
      final settingsRepository = FakeSettingsRepository.closedAfterTest(
        onboardingCompleted: true,
      );
      await studyProgress.recordAnswer(QuizAppFixtures.answerRecord(first));
      await studyProgress.recordAnswer(
        QuizAppFixtures.answerRecord(second, correct: false),
      );

      await tester.pumpApp(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: studyProgress,
        settingsRepository: settingsRepository,
      );

      expect(find.byKey(HomeView.settingsButtonKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(HomeProgressSummary.correctStatKey),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(HomeProgressSummary.incorrectStatKey),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      final robot = QuizAppRobot(tester);
      await robot.openSettings();

      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Estudio'), findsOneWidget);
      expect(
        find.text('Borra tus respuestas, estadísticas y simulacros.'),
        findsOneWidget,
      );
      expect(find.byKey(SettingsPage.resetProgressTileKey), findsOneWidget);

      final shuffleSwitchFinder = find.byKey(
        SettingsPage.shuffleAnswersSwitchKey,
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
      expect(settingsRepository.answerShuffleEnabled, isFalse);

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
      expect(settingsRepository.answerShuffleEnabled, isTrue);

      await robot.requestProgressReset();

      expect(
        find.text(
          'Se borrarán tus respuestas, estadísticas y simulacros. Esta acción no se puede deshacer.',
        ),
        findsOneWidget,
      );

      await robot.confirmProgressReset();

      expect(find.text('Progreso reiniciado'), findsOneWidget);
      expect(studyProgress.recordedAnswers, isEmpty);

      // The information section is the last one, below the fold.
      await tester.scrollUntilVisible(
        find.text('1.0.0+1'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Información'), findsOneWidget);
      expect(find.text('Versión'), findsOneWidget);
      expect(find.byKey(SettingsPage.questionCreditsTileKey), findsNothing);

      Navigator.of(tester.element(find.text('Ajustes'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Tu progreso'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(HomeProgressSummary.correctStatKey),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(HomeProgressSummary.incorrectStatKey),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(HomeProgressSummary.unansweredStatKey),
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
      examRepository: progressStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    await robot.requestProgressReset();
    await robot.confirmProgressReset();

    expect(find.text('No se pudo reiniciar el progreso.'), findsOneWidget);
    expect(progressStore.clearCallCount, 1);
  });
}

final class _FailingClearProgressStore extends FakeExamRepository {
  _FailingClearProgressStore(this.error);

  final Object error;
  int clearCallCount = 0;

  @override
  Future<void> clear() async {
    clearCallCount += 1;
    throw error;
  }
}
