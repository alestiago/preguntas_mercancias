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

  testWidgets('replays onboarding and returns without touching the flag', (
    tester,
  ) async {
    await pumpSettings(tester, showDeveloperOptions: true);

    expect(find.text('Opciones de desarrollador'), findsOneWidget);

    await tester.tap(find.byKey(_replayTile));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-skip-button')));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byKey(_replayTile), findsOneWidget);
    expect(settingsStore.onboardingWriteCount, 0);
  });

  testWidgets('defaults to showing the entry in debug builds', (tester) async {
    expect(const SettingsPage().showDeveloperOptions, isTrue);
  });
}
