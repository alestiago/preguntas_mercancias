import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:posthog_analytics_client/posthog_analytics_client.dart';

void main() {
  group(PostHogAnalyticsClient, () {
    late _FakePosthog posthog;

    setUp(() => posthog = _FakePosthog());

    PostHogAnalyticsClient start() {
      return PostHogAnalyticsClient.start(
        projectToken: 'token',
        posthog: posthog,
      );
    }

    group('configuration', () {
      PostHogConfig configuration() {
        return PostHogAnalyticsClient.configuration(
          projectToken: 'token',
          host: PostHogAnalyticsClient.europeanHost,
        );
      }

      test('uses the project token and host', () {
        final config = configuration();

        expect(config.projectToken, 'token');
        expect(config.host, 'https://eu.i.posthog.com');
      });

      test('starts opted out', () {
        expect(configuration().optOut, isTrue);
      });

      test('collects nothing about the person', () {
        final config = configuration();

        expect(config.personProfiles, PostHogPersonProfiles.never);
        expect(config.disableGeoIp, isTrue);
      });

      test('sends only the events the apps track', () {
        final config = configuration();

        expect(config.captureApplicationLifecycleEvents, isFalse);
        expect(config.sessionReplay, isFalse);
        expect(config.surveys, isFalse);
        expect(config.preloadFeatureFlags, isFalse);
        expect(config.sendFeatureFlagEvent, isFalse);
      });
    });

    test('sets up the SDK, then opts out', () async {
      start();
      await pumpEventQueue();

      expect(posthog.calls, ['setup', 'optOut']);
      expect(posthog.setupConfiguration?.projectToken, 'token');
      expect(posthog.setupConfiguration?.optOut, isTrue);
    });

    test('captures an event with its name and properties', () async {
      start()
        ..setEnabled(true)
        ..capture('exam_finished', {'question_count': 40, 'app': 'scs'});
      await pumpEventQueue();

      expect(posthog.calls, [
        'setup',
        'optOut',
        'optIn',
        'capture exam_finished {question_count: 40, app: scs}',
      ]);
    });

    test('counts a screen by its name, with its properties', () async {
      start().screen('home', {'app': 'scs_preguntas'});
      await pumpEventQueue();

      expect(posthog.calls, [
        'setup',
        'optOut',
        'screen home {app: scs_preguntas}',
      ]);
    });

    test('opts in and out when the choice changes', () async {
      final analytics = start();

      await analytics.setEnabled(true);
      await analytics.setEnabled(false);

      expect(posthog.calls, ['setup', 'optOut', 'optIn', 'optOut']);
    });

    test('keeps the order of calls while setup is slow', () async {
      final setup = Completer<void>();
      posthog.setupResult = () => setup.future;

      final analytics = start();
      unawaited(analytics.setEnabled(true));
      analytics.capture('onboarding_completed', {'app': 'scs_preguntas'});
      unawaited(analytics.setEnabled(false));
      analytics.capture('onboarding_completed', {'app': 'scs_preguntas'});
      await pumpEventQueue();

      expect(posthog.calls, ['setup']);

      setup.complete();
      await pumpEventQueue();

      expect(posthog.calls, [
        'setup',
        'optOut',
        'optIn',
        'capture onboarding_completed {app: scs_preguntas}',
        'optOut',
        'capture onboarding_completed {app: scs_preguntas}',
      ]);
    });

    test('skips a call that fails and sends the next ones', () async {
      posthog.setupResult = () => Future.error(StateError('setup failed'));
      posthog.captureError = StateError('capture failed');
      final analytics = start();

      expect(
        () =>
            analytics.capture('onboarding_completed', {'app': 'scs_preguntas'}),
        returnsNormally,
      );
      analytics.screen('home', {'app': 'scs_preguntas'});
      await pumpEventQueue();

      expect(posthog.calls, [
        'setup',
        'optOut',
        'capture onboarding_completed {app: scs_preguntas}',
        'screen home {app: scs_preguntas}',
      ]);
    });

    test('completes setEnabled when the SDK fails', () async {
      posthog.optInError = StateError('opt-in failed');
      final analytics = start();

      await expectLater(analytics.setEnabled(true), completes);
      expect(posthog.calls, ['setup', 'optOut', 'optIn']);
    });
  });

  group(PostHogProject, () {
    test('none sends nothing', () {
      expect(
        const PostHogProject.none().startClient(),
        isA<NoopAnalyticsClient>(),
      );
    });

    test('is none in a build without a token, like this test', () {
      expect(
        PostHogProject.fromEnvironment().startClient(),
        isA<NoopAnalyticsClient>(),
      );
    });

    test('reads the token from POSTHOG_PROJECT_TOKEN', () {
      // Pinned: build commands and config/posthog.json use this key.
      expect(PostHogProject.environmentKey, 'POSTHOG_PROJECT_TOKEN');
    });
  });
}

/// Records each SDK call as a line, and fails the ones it is told to.
final class _FakePosthog implements Posthog {
  final calls = <String>[];
  PostHogConfig? setupConfiguration;

  /// What setup returns, made only when called so a failure is never left
  /// unhandled.
  Future<void> Function() setupResult = Future.value;
  Object? captureError;
  Object? optInError;

  @override
  Future<void> setup(PostHogConfig config) {
    calls.add('setup');
    setupConfiguration = config;
    return setupResult();
  }

  @override
  Future<void> capture({
    required String eventName,
    Map<String, Object>? properties,
    Map<String, Object>? userProperties,
    Map<String, Object>? userPropertiesSetOnce,
    Map<String, Object?>? options,
  }) {
    calls.add('capture $eventName ${properties ?? {}}');
    // Thrown synchronously, as a platform call may.
    if (captureError case final error?) throw error;
    return Future.value();
  }

  @override
  Future<void> screen({
    required String screenName,
    Map<String, Object>? properties,
    Map<String, Object?>? options,
  }) {
    calls.add('screen $screenName ${properties ?? {}}');
    return Future.value();
  }

  @override
  Future<void> optIn() async {
    calls.add('optIn');
    if (optInError case final error?) throw error;
  }

  @override
  Future<void> optOut() async => calls.add('optOut');

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Not faked: ${invocation.memberName}');
}
