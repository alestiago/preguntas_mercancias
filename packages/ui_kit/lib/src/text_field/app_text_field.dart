import 'package:flutter/material.dart' as material;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A single-line text field with an outline, and optional icons before and
/// after the text.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.leading,
    this.trailing,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.onChanged,
    this.onSubmitted,
    this.semanticLabel,
    this.style,
  });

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
    return Semantics(
      label: semanticLabel,
      textField: true,
      child: material.TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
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
          constraints: const BoxConstraints(minHeight: 48),
          border: border(style.borderColor!, AppLayout.hairline),
          enabledBorder: border(style.borderColor!, AppLayout.hairline),
          focusedBorder: border(style.focusedBorderColor!, 1.5),
        ),
      ),
    );
  }
}

@immutable
class AppTextFieldStyle {
  const AppTextFieldStyle({
    this.textStyle,
    this.hintStyle,
    this.backgroundColor,
    this.borderColor,
    this.focusedBorderColor,
    this.iconColor,
    this.borderRadius,
    this.contentPadding,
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
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      focusedBorderColor: colors.accent,
      iconColor: colors.onSurfaceMuted,
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final Color? backgroundColor;
  final Color? borderColor;

  /// The outline and the cursor while the field has focus.
  final Color? focusedBorderColor;
  final Color? iconColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  AppTextFieldStyle merge(AppTextFieldStyle? other) {
    return AppTextFieldStyle(
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      hintStyle: hintStyle?.merge(other?.hintStyle) ?? other?.hintStyle,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderColor: other?.borderColor ?? borderColor,
      focusedBorderColor: other?.focusedBorderColor ?? focusedBorderColor,
      iconColor: other?.iconColor ?? iconColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      contentPadding: other?.contentPadding ?? contentPadding,
    );
  }
}
