import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A tinted strip with an icon, a short message and an optional action, for a
/// status that appears after something happens, such as a result or a failure.
///
/// Screen readers announce it when it appears.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.icon,
    required this.child,
    this.action,
    this.semanticLabel,
    this.style,
  });

  final Widget icon;

  /// The message, usually a [Text].
  final Widget child;

  /// Usually a text button, shown after the message.
  final Widget? action;

  /// Read by screen readers instead of [icon] and [child]. The [action] is
  /// still read on its own.
  final String? semanticLabel;
  final AppBannerStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppBannerStyle.of(context).merge(this.style);

    Widget message = Row(
      children: [
        IconTheme.merge(
          data: IconThemeData(size: style.iconSize, color: style.iconColor),
          child: icon,
        ),
        SizedBox(width: style.iconSpacing),
        Expanded(
          child: DefaultTextStyle.merge(style: style.textStyle, child: child),
        ),
      ],
    );
    if (semanticLabel case final semanticLabel?) {
      message = Semantics(
        label: semanticLabel,
        child: ExcludeSemantics(child: message),
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style.backgroundColor,
          border: Border.fromBorderSide(style.side!),
          borderRadius: style.borderRadius,
        ),
        child: Padding(
          padding: style.padding!,
          child: Row(
            children: [
              Expanded(child: message),
              if (action case final action?) ...[
                SizedBox(width: style.actionSpacing),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

@immutable
class AppBannerStyle {
  const AppBannerStyle({
    this.backgroundColor,
    this.side,
    this.borderRadius,
    this.padding,
    this.textStyle,
    this.iconSize,
    this.iconColor,
    this.iconSpacing,
    this.actionSpacing,
  });

  /// The style that the theme gives to every [AppBanner].
  static AppBannerStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).bannerStyle);
  }

  static AppBannerStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppBannerStyle(
      backgroundColor: colors.secondaryContainer,
      side: BorderSide.none,
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      textStyle: TextStyle(
        color: colors.onSecondaryContainer,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      iconSize: 22,
      iconColor: colors.onSecondaryContainer,
      iconSpacing: 10,
      actionSpacing: 12,
    );
  }

  final Color? backgroundColor;

  /// The outline. Use [BorderSide.none] for no outline.
  final BorderSide? side;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;

  /// The style of the message.
  final TextStyle? textStyle;
  final double? iconSize;
  final Color? iconColor;

  /// Space between the icon and the message.
  final double? iconSpacing;

  /// Space between the message and the action.
  final double? actionSpacing;

  AppBannerStyle merge(AppBannerStyle? other) {
    return AppBannerStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      side: other?.side ?? side,
      borderRadius: other?.borderRadius ?? borderRadius,
      padding: other?.padding ?? padding,
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      iconSize: other?.iconSize ?? iconSize,
      iconColor: other?.iconColor ?? iconColor,
      iconSpacing: other?.iconSpacing ?? iconSpacing,
      actionSpacing: other?.actionSpacing ?? actionSpacing,
    );
  }
}
