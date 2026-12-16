import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

import 'app_dependencies.dart';
import 'app_dependencies_owner.dart';
import 'quiz_app.dart';
import 'quiz_app_configuration.dart';

/// Runs the app that [configuration] describes, counting what users do with
/// [analytics] (by default, nothing), and selling through [purchaseClient]
/// (by default, nothing for sale).
///
/// The binding must be ready before starting either plugin. Anonymous
/// study stays available when [authenticationClient] is absent or offline.
Future<void> runQuizApp(
  QuizAppConfiguration configuration, {
  AnalyticsRepository? analytics,
  Future<AuthenticationClient?> Function()? authenticationClient,
  PurchaseClient? Function()? purchaseClient,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final authentication = await startAuthentication(authenticationClient);
  final dependencies = AppDependencies.open(
    configuration,
    analyticsRepository: analytics,
    authenticationRepository: authentication,
    purchaseClient: purchaseClient?.call(),
  );

  runApp(
    AppDependenciesOwner(
      dependencies: dependencies,
      child: QuizApp(configuration: configuration, dependencies: dependencies),
    ),
  );
}

/// Bound the wait for the identity provider so offline study can still start.
Future<AuthenticationRepository?> startAuthentication(
  Future<AuthenticationClient?> Function()? startClient,
) async {
  if (startClient == null) return null;
  try {
    final client = await startClient().timeout(const Duration(seconds: 10));
    return client == null ? null : AuthenticationRepository(client: client);
  } on AuthenticationException catch (error) {
    developer.log(
      'Sign-in unavailable (${error.failure.name}).',
      name: 'quiz_app',
    );
  } on TimeoutException {
    developer.log('Sign-in initialization timed out.', name: 'quiz_app');
  }
  return null;
}
