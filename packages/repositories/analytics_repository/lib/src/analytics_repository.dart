import 'dart:developer' as developer;

import 'analytics_client.dart';
import 'analytics_event.dart';
import 'analytics_screen.dart';

/// Counts what users do, without knowing who they are (ADR 0011).
///
/// It sends the apps' [AnalyticsEvent]s and [AnalyticsScreen]s through an
/// [AnalyticsClient], with three rules every provider gets:
///
/// - **Nothing before consent.** It starts disabled and drops every call
///   until [setEnabled] turns it on, whatever the provider does.
/// - **Every call says which app sent it**, as the `app` property, so apps
///   that share a project can be told apart.
/// - **It never fails and never waits.** [track] and [screen] return nothing
///   and swallow a client's error: analytics must not slow down or break a
///   feature.
final class AnalyticsRepository {
  /// Sends the calls of the app named `app` through `client`. The name feeds
  /// the provider's insights, like event names: never change it after a
  /// release.
  AnalyticsRepository({required this._client, required this._app});

  /// Sends nothing: for builds without a provider, tests and screenshots.
  AnalyticsRepository.none()
    : this(client: const NoopAnalyticsClient(), app: 'none');

  final AnalyticsClient _client;
  final String _app;
  var _enabled = false;

  /// Whether the user's choice lets it send.
  bool get isEnabled => _enabled;

  /// Counts [event], when enabled.
  void track(AnalyticsEvent event) {
    if (!_enabled) return;
    _send(
      () => _client.capture(event.name, {...event.properties, 'app': _app}),
    );
  }

  /// Counts a visit to [screen], when enabled.
  void screen(AnalyticsScreen screen) {
    if (!_enabled) return;
    _send(() => _client.screen(screen.id, {'app': _app}));
  }

  /// Starts or stops sending, following the user's choice. Calls made right
  /// after it follow the new choice, without waiting.
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    try {
      await _client.setEnabled(enabled);
    } on Object catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  void _send(void Function() call) {
    try {
      call();
    } on Object catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  void _report(Object error, StackTrace stackTrace) {
    developer.log(
      'An analytics call failed and was skipped.',
      name: 'analytics_repository',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
