import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/onboarding/view/onboarding_view.dart';
import 'package:quiz_app/src/settings/bloc/settings_bloc.dart';
import 'package:quiz_app/src/settings/settings_page.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:ui_kit/ui_kit.dart';

const _replayTile = ValueKey('replay-onboarding-tile');

void main() {
  late FakeSettingsStore settingsStore;
  late FakeQuestionProgressStore progressStore;

  setUp(() {
    settingsStore = FakeSettingsStore.closedAfterTest(
      onboardingCompleted: true,
    );
    progressStore = FakeQuestionProgressStore.closedAfterTest();
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    required bool showDeveloperOptions,
  }) {
    return tester.pumpLocalizedPage(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<QuestionProgressStore>.value(value: progressStore),
          RepositoryProvider<SettingsStore>.value(value: settingsStore),
          RepositoryProvider<WatchedValue<Glossary>>.value(
            value: WatchedValue(Glossary.empty),
          ),
        ],
        child: BlocProvider(
          create: (_) => SettingsBloc(settingsStore: settingsStore),
          child: SettingsPage(showDeveloperOptions: showDeveloperOptions),
        ),
      ),
    );
  }

  testWidgets('hides the replay entry outside debug', (tester) async {
    await pumpSettings(tester, showDeveloperOptions: false);

    expect(find.byKey(_replayTile), findsNothing);
    expect(find.text('Opciones de desarrollador'), findsNothing);
  });

  // Through the whole app, so the pushed route finds SettingsBloc where the
  // app provides it: above the navigator.
  testWidgets('replays onboarding and returns without touching the flag', (
    tester,
  ) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      questionProgressStore: progressStore,
      settingsStore: settingsStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();

    expect(find.text('Opciones de desarrollador'), findsOneWidget);

    await tester.ensureVisible(find.byKey(_replayTile));
    await tester.tap(find.byKey(_replayTile));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-skip-button')));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byKey(_replayTile), findsOneWidget);
    expect(settingsStore.onboardingWriteCount, 0);
  });

  testWidgets('a choice in the replay shows in Settings', (tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      questionProgressStore: progressStore,
      settingsStore: settingsStore,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    await tester.ensureVisible(find.byKey(_replayTile));
    await tester.tap(find.byKey(_replayTile));
    await tester.pumpAndSettle();

    await robot.finishOnboarding(answerShuffleEnabled: false);

    expect(find.byType(OnboardingView), findsNothing);
    expect(settingsStore.answerShuffleEnabled, isFalse);
    expect(
      tester
          .widget<AppSwitch>(
            find.descendant(
              of: find.byKey(const ValueKey('shuffle-answers-switch')),
              matching: find.byType(AppSwitch),
            ),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('defaults to showing the entry in debug builds', (tester) async {
    expect(const SettingsPage().showDeveloperOptions, isTrue);
  });
}
