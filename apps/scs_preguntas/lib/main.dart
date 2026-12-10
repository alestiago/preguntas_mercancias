import 'package:analytics_repository/analytics_repository.dart';
import 'package:posthog_analytics_client/posthog_analytics_client.dart';
import 'package:quiz_app/quiz_app.dart';

import 'src/scs_configuration.dart';

void main() => runQuizApp(
  scsConfiguration,
  analytics: AnalyticsRepository(
    client: PostHogProject.fromEnvironment().startClient(),
    // Sent with every event: never change it after a release.
    app: 'scs_preguntas',
  ),
);
