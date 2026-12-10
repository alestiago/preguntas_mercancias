/// Sends events and screens to an analytics provider, such as PostHog. A data
/// client (ADR 0011): it knows names and properties, not what the apps count.
///
/// Implementations never throw and never make a caller wait: a failure is
/// logged and skipped. They keep the calls in order, so [setEnabled] takes
/// effect before anything sent after it.
abstract interface class AnalyticsClient {
  /// Sends the event [name] with [properties].
  void capture(String name, Map<String, Object> properties);

  /// Sends a visit to the screen [name] with [properties].
  void screen(String name, Map<String, Object> properties);

  /// Lets the provider send, or stops it: the user's choice.
  Future<void> setEnabled(bool enabled);
}

/// Sends nothing: for builds without a provider, tests and screenshots.
final class NoopAnalyticsClient implements AnalyticsClient {
  const NoopAnalyticsClient();

  @override
  void capture(String name, Map<String, Object> properties) {}

  @override
  void screen(String name, Map<String, Object> properties) {}

  @override
  Future<void> setEnabled(bool enabled) async {}
}
