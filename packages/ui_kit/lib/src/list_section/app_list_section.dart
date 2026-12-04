import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A group of rows under an optional label, with hairlines between them.
///
/// Rows usually are [AppListRow]s. Lines start at [dividerIndent], so they can
/// line up with the text of rows that have a leading badge.
class AppListSection extends StatelessWidget {
  const AppListSection({
    super.key,
    this.label,
    required this.children,
    this.dividerIndent = 0,
    this.style,
  });

  /// Usually a short [Text], such as "Más formas de estudiar".
  final Widget? label;
  final List<Widget> children;
  final double dividerIndent;
  final AppListSectionStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppListSectionStyle.of(context).merge(this.style);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label case final label?)
          Padding(
            padding: EdgeInsets.only(bottom: style.labelSpacing!),
            child: Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: style.labelTextStyle,
                child: label,
              ),
            ),
          ),
        for (final (index, child) in children.indexed) ...[
          if (index > 0)
            Padding(
              padding: EdgeInsetsDirectional.only(start: dividerIndent),
              child: SizedBox(
                height: style.dividerThickness,
                child: ColoredBox(color: style.dividerColor!),
              ),
            ),
          child,
        ],
      ],
    );
  }
}

@immutable
class AppListSectionStyle {
  const AppListSectionStyle({
    this.labelTextStyle,
    this.labelSpacing,
    this.dividerColor,
    this.dividerThickness,
  });

  /// The style that the theme gives to every [AppListSection].
  static AppListSectionStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).listSectionStyle);
  }

  static AppListSectionStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppListSectionStyle(
      labelTextStyle: theme.typography.label.copyWith(
        color: theme.colors.onSurfaceMuted,
      ),
      labelSpacing: AppSpacing.space4,
      dividerColor: theme.colors.outline,
      dividerThickness: AppLayout.hairline,
    );
  }

  final TextStyle? labelTextStyle;

  /// Space between the label and the first row.
  final double? labelSpacing;
  final Color? dividerColor;
  final double? dividerThickness;

  AppListSectionStyle merge(AppListSectionStyle? other) {
    return AppListSectionStyle(
      labelTextStyle:
          labelTextStyle?.merge(other?.labelTextStyle) ?? other?.labelTextStyle,
      labelSpacing: other?.labelSpacing ?? labelSpacing,
      dividerColor: other?.dividerColor ?? dividerColor,
      dividerThickness: other?.dividerThickness ?? dividerThickness,
    );
  }
}
