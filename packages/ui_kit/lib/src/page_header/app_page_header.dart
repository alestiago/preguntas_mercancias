import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A page heading below the navigation bar. The badge wraps on narrow screens.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.badge,
    this.subtitle,
    this.subtitleLeading,
    this.style,
  }) : assert(subtitleLeading == null || subtitle != null);

  final Widget title;
  final Widget? badge;
  final Widget? subtitle;
  final Widget? subtitleLeading;
  final AppPageHeaderStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppPageHeaderStyle.of(context).merge(this.style);
    return Padding(
      padding: style.padding!,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.space12,
            runSpacing: AppSpacing.space4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: style.titleTextStyle,
                  child: title,
                ),
              ),
              ?badge,
            ],
          ),
          if (subtitle case final subtitle?) ...[
            const SizedBox(height: AppSpacing.space4),
            Row(
              children: [
                if (subtitleLeading case final leading?) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: 16,
                      color: style.subtitleTextStyle!.color,
                    ),
                    child: leading,
                  ),
                  const SizedBox(width: AppSpacing.space8),
                ],
                Flexible(
                  child: DefaultTextStyle.merge(
                    style: style.subtitleTextStyle,
                    child: subtitle,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

@immutable
class AppPageHeaderStyle {
  const AppPageHeaderStyle({
    this.padding,
    this.titleTextStyle,
    this.subtitleTextStyle,
  });

  static AppPageHeaderStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppPageHeaderStyle(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
        vertical: AppSpacing.space16,
      ),
      titleTextStyle: theme.typography.title.copyWith(
        color: theme.colors.onSurface,
      ),
      subtitleTextStyle: theme.typography.body.copyWith(
        fontSize: 14,
        color: theme.colors.onSurfaceMuted,
      ),
    ).merge(theme.pageHeaderStyle);
  }

  final EdgeInsetsGeometry? padding;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;

  AppPageHeaderStyle merge(AppPageHeaderStyle? other) {
    return AppPageHeaderStyle(
      padding: other?.padding ?? padding,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ??
          other?.titleTextStyle ??
          titleTextStyle,
      subtitleTextStyle:
          subtitleTextStyle?.merge(other?.subtitleTextStyle) ??
          other?.subtitleTextStyle ??
          subtitleTextStyle,
    );
  }
}
