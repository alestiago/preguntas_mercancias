import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:quiz_analytics/quiz_analytics.dart';

/// Sends the apps' [AnalyticsEvent]s to PostHog, anonymously.
///
/// Apps start it through a `PostHogProject`. It starts opted out: nothing is
/// sent until `setEnabled(true)`, which follows the user's choice.
///
/// Calls reach the SDK one after another, in the order they were made: setup
/// first, then each event, so `setEnabled(false)` takes effect before any
/// event tracked after it. A call that fails is logged and skipped; the next
/// ones still go out. The SDK keeps events on disk while offline (Android,
/// iOS) and sends them later.
final class PostHogAnalytics implements Analytics {
  /// Sets up the SDK without waiting for it. Calls made meanwhile wait for
  /// setup.
  ///
  /// Setup runs in a later microtask, so `main` may start this before
  /// `runQuizApp` initializes the Flutter binding, which the SDK needs.
  ///
  /// Every event and screen carries [app] as its `app` property, so apps that
  /// share a project can be told apart.
  ///
  /// On web the SDK ignores setup: posthog-js would read its settings from the
  /// app's `web/index.html` (see this package's README).
  PostHogAnalytics.start({
    required String projectToken,
    required this._app,
    String host = europeanHost,
    @visibleForTesting Posthog? posthog,
  }) : _posthog = posthog ?? Posthog() {
    final configuration = PostHogAnalytics.configuration(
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
  /// replay, surveys or feature flags. Each event in `quiz_analytics` is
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

  final String _app;
  final Posthog _posthog;
  Future<void> _previous = Future<void>.value();

  @override
  void track(AnalyticsEvent event) {
    unawaited(
      _enqueue(
        () => _posthog.capture(
          eventName: event.name,
          properties: {...event.properties, 'app': _app},
        ),
      ),
    );
  }

  @override
  void screen(AnalyticsScreen screen) {
    unawaited(
      _enqueue(
        () => _posthog.screen(screenName: screen.id, properties: {'app': _app}),
      ),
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
      name: 'quiz_analytics_posthog',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
