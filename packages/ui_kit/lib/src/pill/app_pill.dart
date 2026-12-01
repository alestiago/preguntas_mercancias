import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A short value, such as a score or a count, in a rounded container.
class AppPill extends StatelessWidget {
  const AppPill({super.key, required this.child, this.style});

  final Widget child;
  final AppPillStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppPillStyle.defaultsOf(context).merge(this.style);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: style.borderRadius,
      ),
      child: Padding(
        padding: style.padding!,
        child: DefaultTextStyle.merge(
          style: style.textStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: child,
        ),
      ),
    );
  }
}

@immutable
class AppPillStyle {
  const AppPillStyle({
    this.backgroundColor,
    this.borderRadius,
    this.padding,
    this.textStyle,
  });

  static AppPillStyle defaultsOf(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppPillStyle(
      backgroundColor: colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(AppLayout.pillRadius),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: TextStyle(
        color: colorScheme.onPrimaryContainer,
        fontWeight: AppTypography.strongWeight,
      ),
    );
  }

  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;

  AppPillStyle merge(AppPillStyle? other) {
    return AppPillStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      padding: other?.padding ?? padding,
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
    );
  }
}
