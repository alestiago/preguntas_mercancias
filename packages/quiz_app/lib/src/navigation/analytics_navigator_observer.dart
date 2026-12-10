import 'package:flutter/widgets.dart';
import 'package:analytics_repository/analytics_repository.dart';

import 'app_navigator.dart';

/// Counts each screen the user sees, with an [AnalyticsRepository]: when its
/// page
/// opens, and when the user comes back to it.
///
/// It counts [AppPageRoute]s. Dialogs and sheets are not screens, and closing
/// one doesn't count the page under it again. The first route, whose content
/// changes without navigation, counts its screens with `AnalyticsScreenScope`,
/// which subscribes to this observer.
final class AnalyticsNavigatorObserver
    extends RouteObserver<PageRoute<Object?>> {
  AnalyticsNavigatorObserver(this._analytics);

  final AnalyticsRepository _analytics;

  /// Counts [screen]. For `AnalyticsScreenScope`.
  void count(AnalyticsScreen screen) => _analytics.screen(screen);

  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) {
    super.didPush(route, previousRoute);
    _countRoute(route);
  }

  @override
  void didReplace({Route<Object?>? newRoute, Route<Object?>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _countRoute(newRoute);
  }

  @override
  void didPop(Route<Object?> route, Route<Object?>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute) _countRoute(previousRoute);
  }

  void _countRoute(Route<Object?>? route) {
    if (route is AppPageRoute) count(route.screen);
  }
}
