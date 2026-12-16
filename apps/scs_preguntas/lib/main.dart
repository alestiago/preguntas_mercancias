import 'package:analytics_repository/analytics_repository.dart';
import 'package:firebase_authentication_client/firebase_authentication_client.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:posthog_analytics_client/posthog_analytics_client.dart';
import 'package:quiz_app/quiz_app.dart';

import 'firebase_options_production.dart';
import 'src/scs_configuration.dart';

/// Signs in with repaso-prod-9dcc3. Run lib/main_development.dart to use
/// repaso-stg instead.
Future<void> main() => runScsApp(DefaultFirebaseOptions.currentPlatform);

Future<void> runScsApp(FirebaseOptions firebase) => runQuizApp(
  scsConfiguration,
  authenticationClient: FirebaseAuthenticationProject.forApp(
    firebase,
    // The applicationId in android/app/build.gradle.kts.
    androidPackageName: 'com.alestiago.preguntas.scs.enfermeria',
  ).startClient,
  analytics: AnalyticsRepository(
    client: PostHogProject.fromEnvironment().startClient(),
    // Sent with every event: never change it after a release.
    app: 'scs_preguntas',
  ),
);
