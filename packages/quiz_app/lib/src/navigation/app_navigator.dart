import 'package:flutter/material.dart';
import 'package:analytics_repository/analytics_repository.dart';

import 'app_page.dart';

/// Centralizes construction of the app's imperative page routes while keeping
/// Flutter's [Navigator] as the navigation mechanism.
abstract final class AppNavigator {
  static Future<T?> push<T>(BuildContext context, AppPage page) {
    return Navigator.of(context).push<T>(AppPageRoute(page));
  }

  static Future<T?> replace<T, TO>(BuildContext context, AppPage page) {
    return Navigator.of(context).pushReplacement<T, TO>(AppPageRoute(page));
  }

  static void pop<T extends Object?>(BuildContext context, [T? result]) {
    Navigator.of(context).pop<T>(result);
  }
}

/// The route of an [AppPage], which knows the screen it shows.
final class AppPageRoute<T> extends MaterialPageRoute<T> {
  AppPageRoute(AppPage page)
    : screen = page.screen,
      super(
        builder: (_) => page,
        settings: RouteSettings(name: page.screen.id),
      );

  /// The screen analytics counts each time this route shows.
  final AnalyticsScreen screen;
}
