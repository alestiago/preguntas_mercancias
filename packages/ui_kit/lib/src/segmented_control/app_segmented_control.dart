import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// Two to four mutually exclusive views, such as "Simulacros" and
/// "Respuestas", as segments of one control.
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.style,
  }) : assert(segments.length >= 2, 'A segmented control needs two segments.');

  /// Usually [Text]s.
  final List<Widget> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final AppSegmentedControlStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppSegmentedControlStyle.of(context).merge(this.style);
    final innerRadius = BorderRadius.circular(
      style.borderRadius! - style.padding!,
    );

    return Container(
      constraints: BoxConstraints(minHeight: style.height!),
      padding: EdgeInsets.all(style.padding!),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(style.borderRadius!),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, segment) in segments.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: index == selectedIndex,
                  child: material.Material(
                    color: index == selectedIndex
                        ? style.selectedColor
                        : const Color(0x00000000),
                    shape: RoundedRectangleBorder(
                      borderRadius: innerRadius,
                      side: index == selectedIndex
                          ? BorderSide(color: style.selectedBorderColor!)
                          : BorderSide.none,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: material.InkWell(
                      onTap: () => onChanged(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: AppSpacing.space8,
                        ),
                        child: Center(
                          child: DefaultTextStyle.merge(
                            style: index == selectedIndex
                                ? style.selectedTextStyle
                                : style.textStyle,
                            textAlign: TextAlign.center,
                            child: segment,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

@immutable
class AppSegmentedControlStyle {
  const AppSegmentedControlStyle({
    this.backgroundColor,
    this.selectedColor,
    this.selectedBorderColor,
    this.textStyle,
    this.selectedTextStyle,
    this.height,
    this.padding,
    this.borderRadius,
  });

  /// The style that the theme gives to every [AppSegmentedControl].
  static AppSegmentedControlStyle of(BuildContext context) {
    return _defaultsOf(context)
        .merge(UiKitTheme.of(context).segmentedControlStyle);
  }

  static AppSegmentedControlStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final text = theme.typography.body.copyWith(fontSize: 14, height: 1.2);
    return AppSegmentedControlStyle(
      backgroundColor: colors.surfaceMuted,
      selectedColor: colors.surface,
      selectedBorderColor: colors.outline,
      textStyle: text.copyWith(
        fontWeight: FontWeight.w500,
        color: colors.onSurfaceMuted,
      ),
      selectedTextStyle: text.copyWith(
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      height: 40,
      padding: 3,
      borderRadius: AppLayout.controlRadius,
    );
  }

  /// Behind the whole control.
  final Color? backgroundColor;

  /// Behind the selected segment.
  final Color? selectedColor;
  final Color? selectedBorderColor;
  final TextStyle? textStyle;
  final TextStyle? selectedTextStyle;

  /// The minimum height. Large text makes it taller.
  final double? height;

  /// Space around the segments.
  final double? padding;
  final double? borderRadius;

  AppSegmentedControlStyle merge(AppSegmentedControlStyle? other) {
    return AppSegmentedControlStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      selectedColor: other?.selectedColor ?? selectedColor,
      selectedBorderColor: other?.selectedBorderColor ?? selectedBorderColor,
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      selectedTextStyle:
          selectedTextStyle?.merge(other?.selectedTextStyle) ??
          other?.selectedTextStyle,
      height: other?.height ?? height,
      padding: other?.padding ?? padding,
      borderRadius: other?.borderRadius ?? borderRadius,
    );
  }
}
