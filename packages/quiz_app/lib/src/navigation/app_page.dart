import 'package:flutter/widgets.dart';
import 'package:analytics_repository/analytics_repository.dart';

/// A page that `AppNavigator` opens, and the screen that analytics counts
/// when it shows.
///
/// Implemented by every page, so a page without a screen doesn't compile
/// where it is opened.
abstract interface class AppPage implements Widget {
  /// The screen analytics counts each time this page shows.
  AnalyticsScreen get screen;
}
