import 'package:analytics_repository/analytics_repository.dart';

/// Records what reaches the provider, in order, so tests can check it.
final class FakeAnalyticsClient implements AnalyticsClient {
  /// Every event captured: its name and properties.
  final events = <(String, Map<String, Object>)>[];

  /// The name of every screen counted.
  final screens = <String>[];

  /// The last choice passed to [setEnabled], or null before any.
  bool? enabled;

  @override
  void capture(String name, Map<String, Object> properties) =>
      events.add((name, properties));

  @override
  void screen(String name, Map<String, Object> properties) => screens.add(name);

  @override
  Future<void> setEnabled(bool enabled) async => this.enabled = enabled;
}

/// A real [AnalyticsRepository] over [client], already enabled, as after the
/// user consents, so what the app counts reaches [client].
AnalyticsRepository enabledTestAnalytics(FakeAnalyticsClient client) {
  return AnalyticsRepository(client: client, app: 'test')..setEnabled(true);
}
