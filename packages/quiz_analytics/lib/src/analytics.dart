import 'analytics_event.dart';
import 'analytics_screen.dart';

/// Counts what users do, without knowing who they are.
///
/// Sending never fails and never waits: analytics must not slow down or break
/// a feature, so [track] and [screen] return nothing and implementations
/// swallow their own errors. They also queue events while offline.
abstract interface class Analytics {
  /// Counts [event].
  void track(AnalyticsEvent event);

  /// Counts a visit to [screen].
  void screen(AnalyticsScreen screen);

  /// Starts or stops sending, following the user's choice. While disabled,
  /// nothing is sent.
  Future<void> setEnabled(bool enabled);
}

/// Sends nothing: for builds without a provider, tests and screenshots.
final class NoopAnalytics implements Analytics {
  const NoopAnalytics();

  @override
  void track(AnalyticsEvent event) {}

  @override
  void screen(AnalyticsScreen screen) {}

  @override
  Future<void> setEnabled(bool enabled) async {}
}
