import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';

/// A tinted circle that shows a status through its [child], usually an icon.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  final Widget child;

  /// Read by screen readers instead of [child].
  final String? semanticLabel;
  final AppStatusBadgeStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppStatusBadgeStyle.of(context).merge(this.style);
    final color = style.color!;

    final badge = material.CircleAvatar(
      radius: style.radius,
      backgroundColor: style.backgroundColor ?? color.withValues(alpha: 0.12),
      foregroundColor: color,
      child: child,
    );
    if (semanticLabel == null) {
      return badge;
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: badge),
    );
  }
}

@immutable
class AppStatusBadgeStyle {
  const AppStatusBadgeStyle({this.color, this.backgroundColor, this.radius});

  /// The style that the theme gives to every [AppStatusBadge].
  static AppStatusBadgeStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).statusBadgeStyle);
  }

  static AppStatusBadgeStyle _defaultsOf(BuildContext context) {
    return AppStatusBadgeStyle(
      color: UiKitTheme.of(context).colors.onSurfaceVariant,
      radius: 20,
    );
  }

  /// The color of the child.
  final Color? color;

  /// When null, a light tint of [color].
  final Color? backgroundColor;
  final double? radius;

  AppStatusBadgeStyle merge(AppStatusBadgeStyle? other) {
    return AppStatusBadgeStyle(
      color: other?.color ?? color,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      radius: other?.radius ?? radius,
    );
  }
}
