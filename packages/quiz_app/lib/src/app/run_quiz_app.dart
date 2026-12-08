import 'package:flutter/widgets.dart';
import 'package:quiz_analytics/quiz_analytics.dart';

import 'app_dependencies.dart';
import 'app_dependencies_owner.dart';
import 'quiz_app.dart';
import 'quiz_app_configuration.dart';

/// Runs the app that [configuration] describes, counting what users do with
/// [analytics] (by default, nothing).
void runQuizApp(
  QuizAppConfiguration configuration, {
  Analytics analytics = const NoopAnalytics(),
}) {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = AppDependencies.open(
    configuration,
    analytics: analytics,
  );

  runApp(
    AppDependenciesOwner(
      dependencies: dependencies,
      child: QuizApp(configuration: configuration, dependencies: dependencies),
    ),
  );
}
