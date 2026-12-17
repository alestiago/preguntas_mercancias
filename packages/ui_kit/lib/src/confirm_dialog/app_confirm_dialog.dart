import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../button/app_button.dart';
import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// Asks the user to confirm or cancel an action.
///
/// The actions are stacked: the confirm button over the cancel one, both as
/// wide as the dialog.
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
      // Stay inside the themed app when it has a parent navigator (Widgetbook).
      useRootNavigator: false,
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

    return material.Dialog(
      backgroundColor: style.backgroundColor,
      // Large text may not fit: the content scrolls.
      child: SingleChildScrollView(
        child: Padding(
          padding: style.padding!,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: style.titleTextStyle,
                  child: title,
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              DefaultTextStyle.merge(
                style: style.contentTextStyle,
                child: content,
              ),
              const SizedBox(height: AppSpacing.space24),
              AppButton(
                onPressed: onConfirm,
                style: AppButtonStyle(
                  backgroundColor: style.confirmColor,
                  foregroundColor: style.onConfirmColor,
                ),
                child: confirmLabel,
              ),
              const SizedBox(height: AppSpacing.space4),
              AppButton(
                kind: AppButtonKind.quiet,
                onPressed: onCancel,
                style: AppButtonStyle(foregroundColor: style.cancelColor),
                child: cancelLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@immutable
class AppConfirmDialogStyle {
  const AppConfirmDialogStyle({
    this.backgroundColor,
    this.padding,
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
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppConfirmDialogStyle(
      backgroundColor: colors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space24,
        AppSpacing.space24,
        AppSpacing.space24,
        AppSpacing.space16,
      ),
      titleTextStyle: theme.typography.heading.copyWith(
        color: colors.onSurface,
      ),
      contentTextStyle: theme.typography.body.copyWith(
        fontSize: 14.5,
        height: 1.45,
        color: colors.onSurfaceMuted,
      ),
      cancelColor: colors.accent,
      confirmColor: colors.accent,
      onConfirmColor: colors.onAccent,
    );
  }

  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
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
      padding: other?.padding ?? padding,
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
