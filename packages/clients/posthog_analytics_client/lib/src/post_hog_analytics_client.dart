import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:analytics_repository/analytics_repository.dart';

/// Sends analytics calls to PostHog, anonymously: the [AnalyticsClient] that
/// `AnalyticsRepository` uses in the apps (ADR 0011). It knows names and
/// properties, not the apps' events, and the repository adds the `app` tag.
///
/// Apps start it through a `PostHogProject`. It starts opted out: nothing is
/// sent until `setEnabled(true)`, which follows the user's choice (the
/// repository also drops every call until then).
///
/// Calls reach the SDK one after another, in the order they were made: setup
/// first, then each event, so `setEnabled(false)` takes effect before any
/// event tracked after it. A call that fails is logged and skipped; the next
/// ones still go out. The SDK keeps events on disk while offline (Android,
/// iOS) and sends them later.
final class PostHogAnalyticsClient implements AnalyticsClient {
  /// Sets up the SDK without waiting for it. Calls made meanwhile wait for
  /// setup.
  ///
  /// Setup runs in a later microtask, so `main` may start this before
  /// `runQuizApp` initializes the Flutter binding, which the SDK needs.
  ///
  /// On web the SDK ignores setup: posthog-js would read its settings from the
  /// app's `web/index.html` (see this package's README).
  PostHogAnalyticsClient.start({
    required String projectToken,
    String host = europeanHost,
    @visibleForTesting Posthog? posthog,
  }) : _posthog = posthog ?? Posthog() {
    final configuration = PostHogAnalyticsClient.configuration(
      projectToken: projectToken,
      host: host,
    );
    unawaited(_enqueue(() => _posthog.setup(configuration)));
    // Opted out again after setup, because the SDK remembers an opt-in across
    // launches; the app's setting decides, through setEnabled.
    unawaited(setEnabled(false));
  }

  /// PostHog's EU cloud, where the apps' events are stored.
  static const europeanHost = 'https://eu.i.posthog.com';

  /// The SDK settings: opted out, only the events the apps track, and nothing
  /// about the person.
  ///
  /// No person profiles, GeoIP, lifecycle or error autocapture, session
  /// replay, surveys or feature flags. Each event in `analytics_repository` is
  /// counted on purpose; the SDK adds nothing of its own beyond its standard
  /// device and app properties.
  @visibleForTesting
  static PostHogConfig configuration({
    required String projectToken,
    required String host,
  }) {
    return PostHogConfig(projectToken)
      ..host = host
      ..optOut = true
      ..personProfiles = PostHogPersonProfiles.never
      ..disableGeoIp = true
      ..captureApplicationLifecycleEvents = false
      ..sessionReplay = false
      ..surveys = false
      ..preloadFeatureFlags = false
      ..sendFeatureFlagEvent = false;
  }

  final Posthog _posthog;
  Future<void> _previous = Future<void>.value();

  @override
  void capture(String name, Map<String, Object> properties) {
    unawaited(
      _enqueue(() => _posthog.capture(eventName: name, properties: properties)),
    );
  }

  @override
  void screen(String name, Map<String, Object> properties) {
    unawaited(
      _enqueue(() => _posthog.screen(screenName: name, properties: properties)),
    );
  }

  @override
  Future<void> setEnabled(bool enabled) {
    return _enqueue(enabled ? _posthog.optIn : _posthog.optOut);
  }

  /// Runs [call] after every earlier call has finished. The returned future
  /// never fails.
  Future<void> _enqueue(Future<void> Function() call) {
    return _previous = _previous.then((_) => call()).catchError(_report);
  }

  void _report(Object error, StackTrace stackTrace) {
    developer.log(
      'A PostHog call failed and was skipped.',
      name: 'posthog_analytics_client',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
