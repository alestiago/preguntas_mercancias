import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';

/// Asks the user to confirm or cancel an action.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.content,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.style,
  });

  final Widget title;
  final Widget content;
  final Widget cancelLabel;
  final Widget confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final AppConfirmDialogStyle? style;

  /// Shows the dialog. Completes with true only if the user confirms.
  static Future<bool> show(
    BuildContext context, {
    required Widget title,
    required Widget content,
    required Widget cancelLabel,
    required Widget confirmLabel,
    AppConfirmDialogStyle? style,
  }) async {
    final confirmed = await material.showDialog<bool>(
      context: context,
      builder: (dialogContext) => AppConfirmDialog(
        title: title,
        content: content,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
        style: style,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final style = AppConfirmDialogStyle.of(context).merge(this.style);

    // AlertDialog and the buttons style their slots from these values.
    return material.AlertDialog(
      backgroundColor: style.backgroundColor,
      titleTextStyle: style.titleTextStyle,
      contentTextStyle: style.contentTextStyle,
      title: title,
      content: content,
      actions: [
        material.TextButton(
          style: material.TextButton.styleFrom(
            foregroundColor: style.cancelColor,
          ),
          onPressed: onCancel,
          child: cancelLabel,
        ),
        material.FilledButton(
          style: material.FilledButton.styleFrom(
            backgroundColor: style.confirmColor,
            foregroundColor: style.onConfirmColor,
          ),
          onPressed: onConfirm,
          child: confirmLabel,
        ),
      ],
    );
  }
}

/// Properties left null follow the theme.
@immutable
class AppConfirmDialogStyle {
  const AppConfirmDialogStyle({
    this.backgroundColor,
    this.titleTextStyle,
    this.contentTextStyle,
    this.cancelColor,
    this.confirmColor,
    this.onConfirmColor,
  });

  /// The style that the theme gives to every [AppConfirmDialog].
  static AppConfirmDialogStyle of(BuildContext context) {
    return _defaultsOf(context)
        .merge(UiKitTheme.of(context).confirmDialogStyle);
  }

  static AppConfirmDialogStyle _defaultsOf(BuildContext context) {
    return const AppConfirmDialogStyle();
  }

  final Color? backgroundColor;
  final TextStyle? titleTextStyle;
  final TextStyle? contentTextStyle;

  /// The color of the cancel label.
  final Color? cancelColor;

  /// The background of the confirm button.
  final Color? confirmColor;

  /// The color of the confirm label.
  final Color? onConfirmColor;

  AppConfirmDialogStyle merge(AppConfirmDialogStyle? other) {
    return AppConfirmDialogStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ?? other?.titleTextStyle,
      contentTextStyle:
          contentTextStyle?.merge(other?.contentTextStyle) ??
          other?.contentTextStyle,
      cancelColor: other?.cancelColor ?? cancelColor,
      confirmColor: other?.confirmColor ?? confirmColor,
      onConfirmColor: other?.onConfirmColor ?? onConfirmColor,
    );
  }
}
