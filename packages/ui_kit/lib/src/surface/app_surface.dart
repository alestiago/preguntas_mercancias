import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A padded, rounded container that groups related content.
class AppSurface extends StatelessWidget {
  const AppSurface({super.key, required this.child, this.style});

  final Widget child;
  final AppSurfaceStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppSurfaceStyle.defaultsOf(context).merge(this.style);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.color,
        border: Border.fromBorderSide(style.side!),
        borderRadius: style.borderRadius,
      ),
      child: Padding(padding: style.padding!, child: child),
    );
  }
}

@immutable
class AppSurfaceStyle {
  const AppSurfaceStyle({
    this.color,
    this.side,
    this.borderRadius,
    this.padding,
  });

  static AppSurfaceStyle defaultsOf(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppSurfaceStyle(
      color: colorScheme.surface,
      side: BorderSide(color: colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      padding: const EdgeInsets.all(16),
    );
  }

  final Color? color;

  /// The outline. Use [BorderSide.none] for no outline.
  final BorderSide? side;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;

  AppSurfaceStyle merge(AppSurfaceStyle? other) {
    return AppSurfaceStyle(
      color: other?.color ?? color,
      side: other?.side ?? side,
      borderRadius: other?.borderRadius ?? borderRadius,
      padding: other?.padding ?? padding,
    );
  }
}
