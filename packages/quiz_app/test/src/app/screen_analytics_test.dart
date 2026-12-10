import 'package:flutter_test/flutter_test.dart';
import 'package:analytics_repository/analytics_repository.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  late FakeAnalyticsClient client;

  setUp(() => client = FakeAnalyticsClient());

  Future<void> pumpApp(WidgetTester tester, {bool onboarded = true}) {
    return tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      settingsRepository: FakeSettingsRepository.closedAfterTest(
        onboardingCompleted: onboarded,
      ),
      analyticsRepository: enabledTestAnalytics(client),
    );
  }

  testWidgets('counts home when the app opens', (tester) async {
    await pumpApp(tester);

    expect(client.screens, [AnalyticsScreen.home.id]);
  });

  testWidgets('counts each page opened, and home on coming back', (
    tester,
  ) async {
    await pumpApp(tester);
    final robot = QuizAppRobot(tester);

    await robot.openSettings();
    await robot.openExamPresets();
    await robot.back();
    await robot.back();

    expect(client.screens, [
      AnalyticsScreen.home.id,
      AnalyticsScreen.settings.id,
      AnalyticsScreen.examPresets.id,
      AnalyticsScreen.settings.id,
      AnalyticsScreen.home.id,
    ]);
  });

  testWidgets('on first launch, counts onboarding, then home', (tester) async {
    await pumpApp(tester, onboarded: false);

    await QuizAppRobot(tester).finishOnboarding();

    expect(client.screens, [
      AnalyticsScreen.onboarding.id,
      AnalyticsScreen.home.id,
    ]);
  });
}
