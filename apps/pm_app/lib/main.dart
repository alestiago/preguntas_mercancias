import 'package:analytics_repository/analytics_repository.dart';
import 'package:posthog_analytics_client/posthog_analytics_client.dart';
import 'package:quiz_app/quiz_app.dart';

import 'src/pm_configuration.dart';
import 'src/pm_purchase_client.dart';

void main() => runQuizApp(
  pmConfiguration,
  analytics: AnalyticsRepository(
    client: PostHogProject.fromEnvironment().startClient(),
    // Sent with every event: never change it after a release.
    app: 'preguntas_mercancias',
  ),
  purchaseClient: createPmPurchaseClient,
);
