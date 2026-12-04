import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';

/// A small filled circle that shows a status through its [child], usually an
/// icon.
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
    final diameter = style.radius! * 2;

    final badge = Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: style.backgroundColor,
        shape: BoxShape.circle,
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: style.color, size: style.iconSize),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: style.color),
          child: child,
        ),
      ),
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
  const AppStatusBadgeStyle({
    this.color,
    this.backgroundColor,
    this.radius,
    this.iconSize,
  });

  /// The style that the theme gives to every [AppStatusBadge].
  static AppStatusBadgeStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).statusBadgeStyle);
  }

  static AppStatusBadgeStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppStatusBadgeStyle(
      color: colors.onSurface,
      backgroundColor: colors.surfaceMuted,
      radius: 19,
      iconSize: 20,
    );
  }

  /// The color of the child.
  final Color? color;
  final Color? backgroundColor;
  final double? radius;
  final double? iconSize;

  AppStatusBadgeStyle merge(AppStatusBadgeStyle? other) {
    return AppStatusBadgeStyle(
      color: other?.color ?? color,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      radius: other?.radius ?? radius,
      iconSize: other?.iconSize ?? iconSize,
    );
  }
}
