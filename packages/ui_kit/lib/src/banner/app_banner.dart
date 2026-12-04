import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// An icon, a short message and an optional action, for a status that appears
/// after something happens, such as a result or a failure.
///
/// By default it sits inline, without a fill. A style can give it a background
/// and an outline.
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
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppBannerStyle(
      backgroundColor: const Color(0x00000000),
      side: BorderSide.none,
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space8),
      textStyle: theme.typography.body.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
        color: colors.onSurface,
      ),
      iconSize: 18,
      iconColor: colors.onSurfaceMuted,
      iconSpacing: AppSpacing.space8,
      actionSpacing: AppSpacing.space12,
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
