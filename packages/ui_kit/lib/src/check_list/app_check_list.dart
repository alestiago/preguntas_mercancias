import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A short list of what something includes, each item with a check mark
/// before it, such as the features of a plan.
///
/// An item may replace the check with its own icon, such as a dash for what
/// is not included. The check says nothing to screen readers, so an icon that
/// means something else needs its own `semanticLabel`. Each item is read as
/// one: its icon, title and subtitle together.
class AppCheckList extends StatelessWidget {
  const AppCheckList({super.key, required this.items, this.style});

  final List<AppCheckListItem> items;
  final AppCheckListStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppCheckListStyle.of(context).merge(this.style);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) SizedBox(height: style.itemSpacing),
          _AppCheckListRow(item: item, style: style),
        ],
      ],
    );
  }
}

class _AppCheckListRow extends StatelessWidget {
  const _AppCheckListRow({required this.item, required this.style});

  final AppCheckListItem item;
  final AppCheckListStyle style;

  @override
  Widget build(BuildContext context) {
    final iconSize = style.iconSize!;
    final titleStyle = DefaultTextStyle.of(context).style
        .merge(style.titleTextStyle);
    // Centers the icon on the title's first line, whatever the text size.
    final firstLineHeight =
        MediaQuery.textScalerOf(context).scale(titleStyle.fontSize!) *
        (titleStyle.height ?? 1.2);
    final iconOffset = (firstLineHeight - iconSize) / 2;

    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: iconOffset > 0 ? iconOffset : 0),
            child: IconTheme.merge(
              data: IconThemeData(size: iconSize, color: style.iconColor),
              child:
                  item.icon ??
                  const ExcludeSemantics(child: Icon(material.Icons.check)),
            ),
          ),
          SizedBox(width: style.iconSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DefaultTextStyle.merge(
                  style: style.titleTextStyle,
                  child: item.title,
                ),
                if (item.subtitle case final subtitle?) ...[
                  SizedBox(height: style.subtitleSpacing),
                  DefaultTextStyle.merge(
                    style: style.subtitleTextStyle,
                    child: subtitle,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An item of an [AppCheckList].
@immutable
class AppCheckListItem {
  const AppCheckListItem({required this.title, this.subtitle, this.icon});

  /// What is included, usually a short [Text].
  final Widget title;

  /// A detail under the title, such as how much of it is left.
  final Widget? subtitle;

  /// Replaces the check mark, such as with a dash for what is not included.
  /// It takes the list's icon size and color.
  final Widget? icon;
}

@immutable
class AppCheckListStyle {
  const AppCheckListStyle({
    this.iconColor,
    this.iconSize,
    this.iconSpacing,
    this.itemSpacing,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.subtitleSpacing,
  });

  /// The style that the theme gives to every [AppCheckList].
  static AppCheckListStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).checkListStyle);
  }

  static AppCheckListStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppCheckListStyle(
      iconColor: colors.accent,
      iconSize: 20,
      iconSpacing: AppSpacing.space12,
      itemSpacing: AppSpacing.space12,
      titleTextStyle: theme.typography.body.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w500,
      ),
      subtitleTextStyle: theme.typography.label.copyWith(
        color: colors.onSurfaceMuted,
        fontWeight: FontWeight.w400,
      ),
      subtitleSpacing: AppSpacing.space2,
    );
  }

  final Color? iconColor;
  final double? iconSize;

  /// The space between an item's icon and its text.
  final double? iconSpacing;

  /// The space between items.
  final double? itemSpacing;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;

  /// The space between an item's title and its subtitle.
  final double? subtitleSpacing;

  AppCheckListStyle merge(AppCheckListStyle? other) {
    return AppCheckListStyle(
      iconColor: other?.iconColor ?? iconColor,
      iconSize: other?.iconSize ?? iconSize,
      iconSpacing: other?.iconSpacing ?? iconSpacing,
      itemSpacing: other?.itemSpacing ?? itemSpacing,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ?? other?.titleTextStyle,
      subtitleTextStyle:
          subtitleTextStyle?.merge(other?.subtitleTextStyle) ??
          other?.subtitleTextStyle,
      subtitleSpacing: other?.subtitleSpacing ?? subtitleSpacing,
    );
  }
}
