import 'package:analytics_repository/analytics_repository.dart';

import 'post_hog_analytics_client.dart';

/// Where an app's events go: a PostHog project, or none.
///
/// Apps read it from the build: `PostHogProject.fromEnvironment()`, so a build
/// without a token, like `flutter run` or a test, never sends.
sealed class PostHogProject {
  const PostHogProject._();

  /// A project identified by its [token], on PostHog's EU cloud by default.
  const factory PostHogProject({required String token, String host}) =
      _PostHogProject;

  /// No project: nothing is sent.
  const factory PostHogProject.none() = _NoPostHogProject;

  /// The project whose token the build passed in as `POSTHOG_PROJECT_TOKEN`
  /// (`--dart-define-from-file=../../config/posthog.json`), or none.
  factory PostHogProject.fromEnvironment() {
    const token = String.fromEnvironment(environmentKey);
    return token.isEmpty
        ? const PostHogProject.none()
        : PostHogProject(token: token);
  }

  /// The build-time define that holds the project token.
  static const environmentKey = 'POSTHOG_PROJECT_TOKEN';

  /// Starts sending to this project, opted out until `setEnabled(true)`.
  AnalyticsClient startClient();
}

final class _PostHogProject extends PostHogProject {
  const _PostHogProject({
    required this.token,
    this.host = PostHogAnalyticsClient.europeanHost,
  }) : super._();

  final String token;
  final String host;

  @override
  AnalyticsClient startClient() =>
      PostHogAnalyticsClient.start(projectToken: token, host: host);
}

final class _NoPostHogProject extends PostHogProject {
  const _NoPostHogProject() : super._();

  @override
  AnalyticsClient startClient() => const NoopAnalyticsClient();
}
