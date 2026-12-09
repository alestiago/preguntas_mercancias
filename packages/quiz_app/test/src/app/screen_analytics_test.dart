import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_analytics/quiz_analytics.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  late FakeAnalytics analytics;

  setUp(() => analytics = FakeAnalytics());

  Future<void> pumpApp(WidgetTester tester, {bool onboarded = true}) {
    return tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      questionProgressStore: FakeQuestionProgressStore.closedAfterTest(),
      settingsStore: FakeSettingsStore.closedAfterTest(
        onboardingCompleted: onboarded,
      ),
      analytics: analytics,
    );
  }

  testWidgets('counts home when the app opens', (tester) async {
    await pumpApp(tester);

    expect(analytics.screens, [AnalyticsScreen.home]);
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

    expect(analytics.screens, [
      AnalyticsScreen.home,
      AnalyticsScreen.settings,
      AnalyticsScreen.examPresets,
      AnalyticsScreen.settings,
      AnalyticsScreen.home,
    ]);
  });

  testWidgets('on first launch, counts onboarding, then home', (tester) async {
    await pumpApp(tester, onboarded: false);

    await QuizAppRobot(tester).finishOnboarding();

    expect(analytics.screens, [
      AnalyticsScreen.onboarding,
      AnalyticsScreen.home,
    ]);
  });
}
