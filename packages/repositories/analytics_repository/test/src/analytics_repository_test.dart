import 'package:analytics_repository/analytics_repository.dart';
import 'package:test/test.dart';

void main() {
  late _RecordingClient client;
  late AnalyticsRepository analytics;

  setUp(() {
    client = _RecordingClient();
    analytics = AnalyticsRepository(client: client, app: 'test_app');
  });

  test('sends nothing before the user consents', () {
    analytics
      ..track(const OnboardingCompleted())
      ..screen(AnalyticsScreen.home);

    expect(analytics.isEnabled, isFalse);
    expect(client.calls, isEmpty);
  });

  test('sends events and screens once enabled, tagged with the app', () async {
    await analytics.setEnabled(true);

    analytics
      ..track(const OnboardingCompleted())
      ..screen(AnalyticsScreen.home);

    expect(client.calls, [
      'enabled true',
      'capture onboarding_completed {app: test_app}',
      'screen home {app: test_app}',
    ]);
  });

  test('keeps the event properties beside the app', () async {
    await analytics.setEnabled(true);

    analytics.track(const ExamStarted(examId: 'simulacro', questionCount: 30));

    expect(
      client.calls.last,
      'capture exam_started '
      '{exam_id: simulacro, question_count: 30, app: test_app}',
    );
  });

  test('stops sending at once when disabled', () async {
    await analytics.setEnabled(true);
    final disabling = analytics.setEnabled(false);

    analytics.screen(AnalyticsScreen.home);
    await disabling;

    expect(client.calls, ['enabled true', 'enabled false']);
  });

  test('never throws when the client fails', () async {
    final failing = AnalyticsRepository(client: _FailingClient(), app: 'app');

    await expectLater(failing.setEnabled(true), completes);
    expect(() => failing.track(const OnboardingCompleted()), returnsNormally);
    expect(() => failing.screen(AnalyticsScreen.home), returnsNormally);
  });

  test('none sends nothing, even enabled', () async {
    final none = AnalyticsRepository.none();

    await none.setEnabled(true);

    expect(() => none.screen(AnalyticsScreen.home), returnsNormally);
  });
}

final class _RecordingClient implements AnalyticsClient {
  final calls = <String>[];

  @override
  void capture(String name, Map<String, Object> properties) =>
      calls.add('capture $name $properties');

  @override
  void screen(String name, Map<String, Object> properties) =>
      calls.add('screen $name $properties');

  @override
  Future<void> setEnabled(bool enabled) async => calls.add('enabled $enabled');
}

final class _FailingClient implements AnalyticsClient {
  @override
  void capture(String name, Map<String, Object> properties) =>
      throw StateError('No provider.');

  @override
  void screen(String name, Map<String, Object> properties) =>
      throw StateError('No provider.');

  @override
  Future<void> setEnabled(bool enabled) => Future.error(StateError('No.'));
}
