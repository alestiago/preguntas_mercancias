import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A row in a list: an optional leading badge, a title, an optional subtitle
/// and an optional trailing value or control.
///
/// A tappable row shows a chevron unless [showsChevron] is false, as for a row
/// whose trailing control is a switch.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    bool? showsChevron,
    this.style,
  }) : showsChevron = showsChevron ?? onTap != null;

  /// Usually an [AppStatusBadge] with an icon.
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;

  /// A value, such as a count, or a control, such as a switch.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showsChevron;
  final AppListRowStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppListRowStyle.of(context).merge(this.style);

    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: style.minHeight!),
      child: Padding(
        padding: style.padding!,
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              SizedBox(width: style.leadingSpacing),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DefaultTextStyle.merge(
                    style: style.titleTextStyle,
                    child: title,
                  ),
                  if (subtitle case final subtitle?) ...[
                    const SizedBox(height: AppSpacing.space2),
                    DefaultTextStyle.merge(
                      style: style.subtitleTextStyle,
                      child: subtitle,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: AppSpacing.space12),
              DefaultTextStyle.merge(
                style: style.trailingTextStyle,
                child: trailing,
              ),
            ],
            if (showsChevron) ...[
              const SizedBox(width: AppSpacing.space4),
              Icon(
                material.Icons.chevron_right,
                size: 20,
                color: style.chevronColor,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return MergeSemantics(child: row);
    }
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: material.InkWell(onTap: onTap, child: row),
      ),
    );
  }
}

@immutable
class AppListRowStyle {
  const AppListRowStyle({
    this.padding,
    this.minHeight,
    this.leadingSpacing,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.trailingTextStyle,
    this.chevronColor,
  });

  /// The style that the theme gives to every [AppListRow].
  static AppListRowStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).listRowStyle);
  }

  static AppListRowStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppListRowStyle(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space12),
      minHeight: AppLayout.minTouchTarget + AppSpacing.space16,
      leadingSpacing: 14,
      titleTextStyle: theme.typography.body.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: colors.onSurface,
      ),
      subtitleTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: colors.onSurfaceMuted,
      ),
      trailingTextStyle: theme.typography.body.copyWith(
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      chevronColor: colors.onSurfaceMuted,
    );
  }

  final EdgeInsetsGeometry? padding;
  final double? minHeight;

  /// Space between the leading widget and the text.
  final double? leadingSpacing;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final TextStyle? trailingTextStyle;
  final Color? chevronColor;

  AppListRowStyle merge(AppListRowStyle? other) {
    return AppListRowStyle(
      padding: other?.padding ?? padding,
      minHeight: other?.minHeight ?? minHeight,
      leadingSpacing: other?.leadingSpacing ?? leadingSpacing,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ?? other?.titleTextStyle,
      subtitleTextStyle:
          subtitleTextStyle?.merge(other?.subtitleTextStyle) ??
          other?.subtitleTextStyle,
      trailingTextStyle:
          trailingTextStyle?.merge(other?.trailingTextStyle) ??
          other?.trailingTextStyle,
      chevronColor: other?.chevronColor ?? chevronColor,
    );
  }
}
