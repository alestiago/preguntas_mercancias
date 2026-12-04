import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// The bar at the top of a screen: an optional leading button, a title, actions
/// and, below them, an optional [bottom], such as a progress bar.
///
/// Use it as a scaffold's app bar: it has a preferred size. Without a
/// [leading] widget, it shows a back button when the route can go back.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.title,
    this.actions = const [],
    this.bottom,
    this.bottomHeight = 0,
    this.style,
  });

  /// Usually a back or close icon button.
  final Widget? leading;

  /// Whether to show a back button when there is no [leading] widget and the
  /// route can go back.
  final bool automaticallyImplyLeading;

  /// Usually a [Text]. It may be a row, for a title with a timer or a count.
  final Widget? title;

  /// Usually icon buttons.
  final List<Widget> actions;

  /// Shown under the bar, such as a thin progress bar.
  final Widget? bottom;

  /// The height that [bottom] needs, for [preferredSize].
  final double bottomHeight;
  final AppTopBarStyle? style;

  static const _height = 56.0;

  @override
  Size get preferredSize => Size.fromHeight(_height + bottomHeight);

  @override
  Widget build(BuildContext context) {
    final style = AppTopBarStyle.of(context).merge(this.style);
    final leading =
        this.leading ??
        (automaticallyImplyLeading && (ModalRoute.of(context)?.canPop ?? false)
            ? const material.BackButton()
            : null);

    return ColoredBox(
      color: style.backgroundColor!,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _height,
              child: Padding(
                padding: style.padding!,
                child: IconTheme.merge(
                  data: IconThemeData(color: style.iconColor, size: 22),
                  child: Row(
                    children: [
                      if (leading case final leading?) ...[
                        leading,
                        const SizedBox(width: AppSpacing.space4),
                      ] else
                        const SizedBox(width: AppSpacing.space12),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: DefaultTextStyle.merge(
                            style: style.titleTextStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: title ?? const SizedBox(),
                          ),
                        ),
                      ),
                      IconTheme.merge(
                        data: IconThemeData(color: style.actionsIconColor),
                        child: DefaultTextStyle.merge(
                          style: style.actionsTextStyle,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: actions,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

@immutable
class AppTopBarStyle {
  const AppTopBarStyle({
    this.backgroundColor,
    this.padding,
    this.titleTextStyle,
    this.iconColor,
    this.actionsIconColor,
    this.actionsTextStyle,
  });

  /// The style that the theme gives to every [AppTopBar].
  static AppTopBarStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).topBarStyle);
  }

  static AppTopBarStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppTopBarStyle(
      backgroundColor: colors.background,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
      titleTextStyle: theme.typography.body.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      iconColor: colors.onSurface,
      actionsIconColor: colors.onSurfaceMuted,
      actionsTextStyle: theme.typography.label.copyWith(
        fontSize: 14,
        color: colors.onSurfaceMuted,
      ),
    );
  }

  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final TextStyle? titleTextStyle;

  /// The color of the leading icon.
  final Color? iconColor;
  final Color? actionsIconColor;

  /// For text among the actions, such as a count.
  final TextStyle? actionsTextStyle;

  AppTopBarStyle merge(AppTopBarStyle? other) {
    return AppTopBarStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      padding: other?.padding ?? padding,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ?? other?.titleTextStyle,
      iconColor: other?.iconColor ?? iconColor,
      actionsIconColor: other?.actionsIconColor ?? actionsIconColor,
      actionsTextStyle:
          actionsTextStyle?.merge(other?.actionsTextStyle) ??
          other?.actionsTextStyle,
    );
  }
}
