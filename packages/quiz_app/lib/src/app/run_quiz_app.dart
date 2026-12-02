import 'package:flutter/widgets.dart';

import 'app_dependencies.dart';
import 'app_dependencies_owner.dart';
import 'quiz_app.dart';
import 'quiz_app_configuration.dart';

/// Runs the app that [configuration] describes.
void runQuizApp(QuizAppConfiguration configuration) {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = AppDependencies.open(configuration);

  runApp(
    AppDependenciesOwner(
      dependencies: dependencies,
      child: QuizApp(configuration: configuration, dependencies: dependencies),
    ),
  );
}
