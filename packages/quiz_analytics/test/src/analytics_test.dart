import 'package:quiz_analytics/quiz_analytics.dart';
import 'package:test/test.dart';

void main() {
  group(NoopAnalytics, () {
    test('accepts every call without sending anything', () async {
      const analytics = NoopAnalytics();

      analytics
        ..track(const OnboardingCompleted())
        ..screen(AnalyticsScreen.home);
      await expectLater(analytics.setEnabled(false), completes);
      await expectLater(analytics.setEnabled(true), completes);
    });
  });
}
