import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/settings/bloc/settings_bloc.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_repository/exam_repository.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_app/testing.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

const _replayTile = SettingsPage.replayOnboardingTileKey;

void main() {
  late FakeSettingsRepository settingsRepository;
  late FakeExamRepository progressStore;
  late FakeStudyProgressRepository studyProgress;

  setUp(() {
    settingsRepository = FakeSettingsRepository.closedAfterTest(
      onboardingCompleted: true,
    );
    progressStore = FakeExamRepository.closedAfterTest();
    studyProgress = FakeStudyProgressRepository.closedAfterTest();
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    required bool showDeveloperOptions,
  }) {
    return tester.pumpLocalizedPage(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ExamRepository>.value(value: progressStore),
          RepositoryProvider<StudyProgressRepository>.value(
            value: studyProgress,
          ),
          RepositoryProvider<SettingsRepository>.value(
            value: settingsRepository,
          ),
          RepositoryProvider<EntitlementRepository>.value(
            value: FakeEntitlementRepository.closedAfterTest(),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  SettingsBloc(settingsRepository: settingsRepository),
            ),
            BlocProvider(
              create: (_) =>
                  GlossaryTermsCubit(questionBank: testQuestionBank()),
            ),
          ],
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
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      settingsRepository: settingsRepository,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();

    expect(find.text('Opciones de desarrollador'), findsOneWidget);

    await tester.ensureVisible(find.byKey(_replayTile));
    await robot.replayOnboarding();

    expect(find.byType(OnboardingView), findsOneWidget);

    await robot.skipOnboarding();

    expect(find.byType(OnboardingView), findsNothing);
    expect(find.byKey(_replayTile), findsOneWidget);
    expect(settingsRepository.onboardingWriteCount, 0);
  });

  testWidgets('a choice in the replay shows in Settings', (tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: progressStore,
      studyProgressRepository: studyProgress,
      settingsRepository: settingsRepository,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    await tester.ensureVisible(find.byKey(_replayTile));
    await robot.replayOnboarding();

    await robot.finishOnboarding(answerShuffleEnabled: false);

    expect(find.byType(OnboardingView), findsNothing);
    expect(settingsRepository.answerShuffleEnabled, isFalse);
    // Settings stay scrolled to the replay entry, below the switch.
    await tester.scrollUntilVisible(
      find.byKey(SettingsPage.shuffleAnswersSwitchKey),
      -200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      tester
          .widget<AppSwitch>(
            find.descendant(
              of: find.byKey(SettingsPage.shuffleAnswersSwitchKey),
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
