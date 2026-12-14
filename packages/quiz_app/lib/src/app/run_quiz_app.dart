import 'package:flutter/widgets.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

import 'app_dependencies.dart';
import 'app_dependencies_owner.dart';
import 'quiz_app.dart';
import 'quiz_app_configuration.dart';

/// Runs the app that [configuration] describes, counting what users do with
/// [analytics] (by default, nothing), and selling through [purchaseClient]
/// (by default, nothing for sale).
///
/// [purchaseClient] is built only once the binding is ready, as store
/// plugins need it.
void runQuizApp(
  QuizAppConfiguration configuration, {
  AnalyticsRepository? analytics,
  PurchaseClient? Function()? purchaseClient,
}) {
  WidgetsFlutterBinding.ensureInitialized();

  final dependencies = AppDependencies.open(
    configuration,
    analyticsRepository: analytics,
    purchaseClient: purchaseClient?.call(),
  );

  runApp(
    AppDependenciesOwner(
      dependencies: dependencies,
      child: QuizApp(configuration: configuration, dependencies: dependencies),
    ),
  );
}
