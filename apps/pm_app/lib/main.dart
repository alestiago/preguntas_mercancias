import 'package:quiz_analytics_posthog/quiz_analytics_posthog.dart';
import 'package:quiz_app/quiz_app.dart';

import 'src/pm_configuration.dart';

void main() => runQuizApp(
  pmConfiguration,
  // `app` is sent with every event: never change it after a release.
  analytics: PostHogProject.fromEnvironment().startAnalytics(
    app: 'preguntas_mercancias',
  ),
);
