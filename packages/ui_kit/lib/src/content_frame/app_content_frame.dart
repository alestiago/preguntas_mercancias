import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Centers [child] and limits its width, so content stays readable on wide
/// screens.
class AppContentFrame extends StatelessWidget {
  const AppContentFrame({
    super.key,
    required this.child,
    this.heightFactor,
    this.style,
  });

  final Widget child;

  /// See [Center.heightFactor]. Use 1 to be only as tall as [child].
  final double? heightFactor;
  final AppContentFrameStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppContentFrameStyle.defaultsOf(context).merge(this.style);

    return Center(
      heightFactor: heightFactor,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style.maxWidth!),
        child: Padding(padding: style.padding!, child: child),
      ),
    );
  }
}

@immutable
class AppContentFrameStyle {
  const AppContentFrameStyle({this.maxWidth, this.padding});

  static AppContentFrameStyle defaultsOf(BuildContext context) {
    return const AppContentFrameStyle(
      maxWidth: AppLayout.maxContentWidth,
      padding: EdgeInsets.zero,
    );
  }

  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  AppContentFrameStyle merge(AppContentFrameStyle? other) {
    return AppContentFrameStyle(
      maxWidth: other?.maxWidth ?? maxWidth,
      padding: other?.padding ?? padding,
    );
  }
}
