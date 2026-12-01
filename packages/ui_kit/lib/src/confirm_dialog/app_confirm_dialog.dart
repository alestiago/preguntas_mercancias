import 'package:flutter/material.dart';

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
    final confirmed = await showDialog<bool>(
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
    final style = AppConfirmDialogStyle.defaultsOf(context).merge(this.style);

    // AlertDialog and the buttons style their slots from these values.
    return AlertDialog(
      backgroundColor: style.backgroundColor,
      titleTextStyle: style.titleTextStyle,
      contentTextStyle: style.contentTextStyle,
      title: title,
      content: content,
      actions: [
        TextButton(
          style: style.cancelButtonStyle,
          onPressed: onCancel,
          child: cancelLabel,
        ),
        FilledButton(
          style: style.confirmButtonStyle,
          onPressed: onConfirm,
          child: confirmLabel,
        ),
      ],
    );
  }
}

/// Properties left null use the ambient dialog and button themes.
@immutable
class AppConfirmDialogStyle {
  const AppConfirmDialogStyle({
    this.backgroundColor,
    this.titleTextStyle,
    this.contentTextStyle,
    this.cancelButtonStyle,
    this.confirmButtonStyle,
  });

  static AppConfirmDialogStyle defaultsOf(BuildContext context) {
    return const AppConfirmDialogStyle();
  }

  final Color? backgroundColor;
  final TextStyle? titleTextStyle;
  final TextStyle? contentTextStyle;
  final ButtonStyle? cancelButtonStyle;
  final ButtonStyle? confirmButtonStyle;

  AppConfirmDialogStyle merge(AppConfirmDialogStyle? other) {
    return AppConfirmDialogStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ?? other?.titleTextStyle,
      contentTextStyle:
          contentTextStyle?.merge(other?.contentTextStyle) ??
          other?.contentTextStyle,
      cancelButtonStyle: other?.cancelButtonStyle ?? cancelButtonStyle,
      confirmButtonStyle: other?.confirmButtonStyle ?? confirmButtonStyle,
    );
  }
}
