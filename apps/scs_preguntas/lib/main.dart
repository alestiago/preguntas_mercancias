import 'package:quiz_analytics_posthog/quiz_analytics_posthog.dart';
import 'package:quiz_app/quiz_app.dart';

import 'src/scs_configuration.dart';

void main() => runQuizApp(
  scsConfiguration,
  // `app` is sent with every event: never change it after a release.
  analytics: PostHogProject.fromEnvironment().startAnalytics(
    app: 'scs_preguntas',
  ),
);
