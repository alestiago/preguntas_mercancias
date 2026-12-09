import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A value shown like a form field under its [label], which opens something
/// to change it when tapped, such as a sheet.
///
/// Unlike a text field, the value is not typed in place. Screen readers read
/// the label and the value as one button.
class AppFieldButton extends StatelessWidget {
  const AppFieldButton({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.style,
  });

  /// Usually a short [Text], such as "Acierto".
  final Widget label;

  /// Usually a [Text], such as "+1". Its own style wins over the field's, so
  /// a caller may color one value.
  final Widget value;
  final VoidCallback onTap;
  final AppFieldButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppFieldButtonStyle.of(context).merge(this.style);
    final shape = RoundedRectangleBorder(
      borderRadius: style.borderRadius!,
      side: BorderSide(color: style.borderColor!),
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              child: DefaultTextStyle.merge(
                style: style.labelTextStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: label,
              ),
            ),
            SizedBox(height: style.labelSpacing),
            material.Material(
              color: style.backgroundColor,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: material.InkWell(
                onTap: onTap,
                child: SizedBox(
                  height: style.height,
                  child: Padding(
                    padding: style.padding!,
                    child: Center(
                      child: DefaultTextStyle.merge(
                        style: style.valueTextStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: value,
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
class AppFieldButtonStyle {
  const AppFieldButtonStyle({
    this.labelTextStyle,
    this.valueTextStyle,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.padding,
    this.height,
    this.labelSpacing,
  });

  /// The style that the theme gives to every [AppFieldButton].
  static AppFieldButtonStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).fieldButtonStyle);
  }

  static AppFieldButtonStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppFieldButtonStyle(
      labelTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w500,
        color: colors.onSurfaceMuted,
      ),
      valueTextStyle: theme.typography.body.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
      height: 48,
      labelSpacing: AppSpacing.space4 + 2,
    );
  }

  final TextStyle? labelTextStyle;
  final TextStyle? valueTextStyle;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? height;

  /// The space between the label and the field.
  final double? labelSpacing;

  AppFieldButtonStyle merge(AppFieldButtonStyle? other) {
    return AppFieldButtonStyle(
      labelTextStyle:
          labelTextStyle?.merge(other?.labelTextStyle) ?? other?.labelTextStyle,
      valueTextStyle:
          valueTextStyle?.merge(other?.valueTextStyle) ?? other?.valueTextStyle,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderColor: other?.borderColor ?? borderColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      padding: other?.padding ?? padding,
      height: other?.height ?? height,
      labelSpacing: other?.labelSpacing ?? labelSpacing,
    );
  }
}
