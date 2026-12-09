import 'package:quiz_analytics/quiz_analytics.dart';

/// Records what the app counts, in order, so tests can check it.
final class FakeAnalytics implements Analytics {
  /// Every event tracked.
  final events = <AnalyticsEvent>[];

  /// Every screen counted.
  final screens = <AnalyticsScreen>[];

  /// The last choice passed to [setEnabled], or null before any.
  bool? enabled;

  @override
  void track(AnalyticsEvent event) => events.add(event);

  @override
  void screen(AnalyticsScreen screen) => screens.add(screen);

  @override
  Future<void> setEnabled(bool enabled) async => this.enabled = enabled;
}
