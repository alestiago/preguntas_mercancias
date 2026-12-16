import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A short value, such as a score or a count, in a rounded container.
///
/// The child may be a row with an icon, which the pill also styles.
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
        child: IconTheme.merge(
          data: IconThemeData(size: style.iconSize, color: style.iconColor),
          child: DefaultTextStyle.merge(
            style: style.textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: child,
          ),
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
    this.iconSize,
    this.iconColor,
  });

  /// The style that the theme gives to every [AppPill].
  static AppPillStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).pillStyle);
  }

  static AppPillStyle premium(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return _tone(colors.premiumAccent, colors.onPremiumAccent);
  }

  static AppPillStyle success(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return _tone(colors.accentContainer, colors.onAccentContainer);
  }

  static AppPillStyle warning(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return _tone(colors.reviewContainer, colors.reviewText);
  }

  static AppPillStyle _tone(Color background, Color foreground) => AppPillStyle(
    backgroundColor: background,
    iconColor: foreground,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    textStyle: TextStyle(
      color: foreground,
      fontSize: 12,
      height: 1,
      fontWeight: FontWeight.w600,
    ),
  );

  static AppPillStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppPillStyle(
      backgroundColor: colors.accentContainer,
      borderRadius: BorderRadius.circular(AppLayout.pillRadius),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: 6,
      ),
      textStyle: theme.typography.label.copyWith(
        color: colors.onAccentContainer,
        fontWeight: FontWeight.w600,
      ),
      iconSize: 16,
      iconColor: colors.onAccentContainer,
    );
  }

  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final double? iconSize;
  final Color? iconColor;

  AppPillStyle merge(AppPillStyle? other) {
    return AppPillStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      padding: other?.padding ?? padding,
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      iconSize: other?.iconSize ?? iconSize,
      iconColor: other?.iconColor ?? iconColor,
    );
  }
}
