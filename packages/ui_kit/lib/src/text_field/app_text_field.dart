import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A single-line text field with an outline, and optional icons before and
/// after the text.
///
/// An optional [label] goes above the field and an [error] below it, styled
/// like an [AppFieldButton], so typed and chosen values line up in a form.
/// Screen readers read the label, the text and the error together.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.error,
    this.controller,
    this.focusNode,
    this.hint,
    this.leading,
    this.trailing,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.onChanged,
    this.onSubmitted,
    this.semanticLabel,
    this.style,
  });

  /// Usually a short [Text], such as "Nombre", shown above the field.
  final Widget? label;

  /// Usually a [Text] that says what is wrong with the value, shown below the
  /// field, whose outline then takes the error color. Null when the value is
  /// fine.
  final Widget? error;

  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Shown while the field is empty, usually a [Text].
  final Widget? hint;

  /// Usually an [Icon], such as a magnifying glass.
  final Widget? leading;

  /// Usually an icon button, such as one that clears the text.
  final Widget? trailing;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Read by screen readers as the field's name.
  final String? semanticLabel;
  final AppTextFieldStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppTextFieldStyle.of(context).merge(this.style);
    material.OutlineInputBorder border(Color color, double width) {
      return material.OutlineInputBorder(
        borderRadius: style.borderRadius!,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final iconTheme = IconThemeData(color: style.iconColor, size: 20);
    final hasError = error != null;
    final field = Semantics(
      label: semanticLabel,
      textField: true,
      child: material.TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        textAlign: textAlign,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: style.textStyle,
        cursorColor: style.focusedBorderColor,
        decoration: material.InputDecoration(
          isDense: true,
          filled: true,
          fillColor: style.backgroundColor,
          hint: hint == null
              ? null
              : DefaultTextStyle.merge(style: style.hintStyle, child: hint!),
          prefixIcon: leading == null
              ? null
              : IconTheme.merge(data: iconTheme, child: leading!),
          suffixIcon: trailing == null
              ? null
              : IconTheme.merge(data: iconTheme, child: trailing!),
          contentPadding: style.contentPadding,
          constraints: BoxConstraints(minHeight: style.height!),
          border: border(style.borderColor!, AppLayout.hairline),
          enabledBorder: hasError
              ? border(style.errorColor!, AppLayout.hairline)
              : border(style.borderColor!, AppLayout.hairline),
          focusedBorder: hasError
              ? border(style.errorColor!, 1.5)
              : border(style.focusedBorderColor!, 1.5),
        ),
      ),
    );
    if (label == null && error == null) {
      return field;
    }

    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label case final label?) ...[
            DefaultTextStyle.merge(
              style: style.labelTextStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: label,
            ),
            SizedBox(height: style.labelSpacing),
          ],
          field,
          if (error case final error?) ...[
            SizedBox(height: style.errorSpacing),
            DefaultTextStyle.merge(style: style.errorTextStyle, child: error),
          ],
        ],
      ),
    );
  }
}

@immutable
class AppTextFieldStyle {
  const AppTextFieldStyle({
    this.textStyle,
    this.hintStyle,
    this.labelTextStyle,
    this.errorTextStyle,
    this.backgroundColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.iconColor,
    this.borderRadius,
    this.contentPadding,
    this.height,
    this.labelSpacing,
    this.errorSpacing,
  });

  /// The style that the theme gives to every [AppTextField].
  static AppTextFieldStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).textFieldStyle);
  }

  static AppTextFieldStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppTextFieldStyle(
      textStyle: theme.typography.body.copyWith(
        fontSize: 15.5,
        color: colors.onSurface,
      ),
      hintStyle: theme.typography.body.copyWith(
        fontSize: 15.5,
        color: colors.onSurfaceMuted,
      ),
      // The label, height and spacing are AppFieldButton's, so both line
      // up in a form.
      labelTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w500,
        color: colors.onSurfaceMuted,
      ),
      errorTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w500,
        color: colors.incorrect,
      ),
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      focusedBorderColor: colors.accent,
      errorColor: colors.incorrect,
      iconColor: colors.onSurfaceMuted,
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      height: 48,
      labelSpacing: AppSpacing.space4 + 2,
      errorSpacing: AppSpacing.space4 + 2,
    );
  }

  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final TextStyle? labelTextStyle;
  final TextStyle? errorTextStyle;
  final Color? backgroundColor;
  final Color? borderColor;

  /// The outline and the cursor while the field has focus.
  final Color? focusedBorderColor;

  /// The outline while the field shows an error.
  final Color? errorColor;
  final Color? iconColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  /// The least height of the field, without its label and error.
  final double? height;

  /// The space between the label and the field.
  final double? labelSpacing;

  /// The space between the field and the error.
  final double? errorSpacing;

  AppTextFieldStyle merge(AppTextFieldStyle? other) {
    return AppTextFieldStyle(
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      hintStyle: hintStyle?.merge(other?.hintStyle) ?? other?.hintStyle,
      labelTextStyle:
          labelTextStyle?.merge(other?.labelTextStyle) ?? other?.labelTextStyle,
      errorTextStyle:
          errorTextStyle?.merge(other?.errorTextStyle) ?? other?.errorTextStyle,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderColor: other?.borderColor ?? borderColor,
      focusedBorderColor: other?.focusedBorderColor ?? focusedBorderColor,
      errorColor: other?.errorColor ?? errorColor,
      iconColor: other?.iconColor ?? iconColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      contentPadding: other?.contentPadding ?? contentPadding,
      height: other?.height ?? height,
      labelSpacing: other?.labelSpacing ?? labelSpacing,
      errorSpacing: other?.errorSpacing ?? errorSpacing,
    );
  }
}
