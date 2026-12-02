import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A short value, such as a score or a count, in a rounded container.
class AppPill extends StatelessWidget {
  const AppPill({super.key, required this.child, this.style});

  final Widget child;
  final AppPillStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppPillStyle.of(context).merge(this.style);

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

  /// The style that the theme gives to every [AppPill].
  static AppPillStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).pillStyle);
  }

  static AppPillStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppPillStyle(
      backgroundColor: colors.primaryContainer,
      borderRadius: BorderRadius.circular(AppLayout.pillRadius),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: TextStyle(
        color: colors.onPrimaryContainer,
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
