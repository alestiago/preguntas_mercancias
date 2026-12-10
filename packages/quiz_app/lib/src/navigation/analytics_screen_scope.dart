import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:analytics_repository/analytics_repository.dart';

import 'analytics_navigator_observer.dart';

/// Counts [screen] for content that shows without navigation, like the
/// onboarding gate's: when it appears, and when the user comes back to its
/// route.
///
/// Pages that `AppNavigator` opens don't need it: their route is counted.
/// Give each screen its own key, so a new screen counts when it replaces
/// another.
class AnalyticsScreenScope extends StatefulWidget {
  const AnalyticsScreenScope({
    super.key,
    required this.screen,
    required this.child,
  });

  final AnalyticsScreen screen;
  final Widget child;

  @override
  State<AnalyticsScreenScope> createState() => _AnalyticsScreenScopeState();
}

class _AnalyticsScreenScopeState extends State<AnalyticsScreenScope>
    with RouteAware {
  late final AnalyticsNavigatorObserver _observer = context
      .read<AnalyticsNavigatorObserver>();
  PageRoute<Object?>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<Object?> && route != _route) {
      _observer
        ..unsubscribe(this)
        // Calls didPush, which counts the screen.
        ..subscribe(this, route);
      _route = route;
    }
  }

  @override
  void dispose() {
    _observer.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPush() => _observer.count(widget.screen);

  @override
  void didPopNext() => _observer.count(widget.screen);

  @override
  Widget build(BuildContext context) => widget.child;
}
