import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A centered message for empty and failure states: an illustration or an
/// icon, an optional title, the message and an optional action.
class AppMessagePanel extends StatelessWidget {
  const AppMessagePanel({
    super.key,
    this.icon,
    this.illustration,
    this.title,
    required this.message,
    this.action,
    this.style,
  });

  /// Shown in a filled circle when there is no [illustration].
  final Widget? icon;

  /// Usually an image. Shown instead of [icon].
  final Widget? illustration;
  final Widget? title;
  final Widget message;

  /// Usually a button.
  final Widget? action;
  final AppMessagePanelStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppMessagePanelStyle.of(context).merge(this.style);
    final visual = switch ((illustration, icon)) {
      (final Widget illustration, _) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: style.illustrationHeight!),
        child: illustration,
      ),
      (null, final Widget icon) => Container(
        width: style.iconBackgroundSize,
        height: style.iconBackgroundSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: style.iconBackgroundColor,
          shape: BoxShape.circle,
        ),
        child: IconTheme.merge(
          data: IconThemeData(size: style.iconSize, color: style.iconColor),
          child: icon,
        ),
      ),
      (null, null) => null,
    };

    return Center(
      child: Padding(
        padding: style.padding!,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (visual != null) ...[visual, SizedBox(height: style.spacing)],
            if (title case final title?) ...[
              DefaultTextStyle.merge(
                style: style.titleTextStyle,
                textAlign: TextAlign.center,
                child: title,
              ),
              const SizedBox(height: AppSpacing.space8),
            ],
            DefaultTextStyle.merge(
              style: style.messageTextStyle,
              textAlign: TextAlign.center,
              child: message,
            ),
            if (action case final action?) ...[
              SizedBox(height: style.actionSpacing),
              action,
            ],
          ],
        ),
      ),
    );
  }
}

@immutable
class AppMessagePanelStyle {
  const AppMessagePanelStyle({
    this.padding,
    this.iconSize,
    this.iconColor,
    this.iconBackgroundColor,
    this.iconBackgroundSize,
    this.illustrationHeight,
    this.titleTextStyle,
    this.messageTextStyle,
    this.spacing,
    this.actionSpacing,
  });

  /// The style that the theme gives to every [AppMessagePanel].
  static AppMessagePanelStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).messagePanelStyle);
  }

  static AppMessagePanelStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppMessagePanelStyle(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space32,
        vertical: AppSpacing.space24,
      ),
      iconSize: 28,
      iconColor: colors.onSurfaceMuted,
      iconBackgroundColor: colors.surfaceMuted,
      iconBackgroundSize: 64,
      illustrationHeight: 150,
      titleTextStyle: theme.typography.heading.copyWith(
        color: colors.onSurface,
      ),
      messageTextStyle: theme.typography.body.copyWith(
        height: 1.45,
        color: colors.onSurfaceMuted,
      ),
      spacing: AppSpacing.space24,
      actionSpacing: AppSpacing.space24,
    );
  }

  final EdgeInsetsGeometry? padding;
  final double? iconSize;
  final Color? iconColor;

  /// The circle behind the icon.
  final Color? iconBackgroundColor;
  final double? iconBackgroundSize;

  /// The tallest an illustration may be.
  final double? illustrationHeight;
  final TextStyle? titleTextStyle;
  final TextStyle? messageTextStyle;

  /// Space between the icon or illustration and the text.
  final double? spacing;

  /// Space between the message and the action.
  final double? actionSpacing;

  AppMessagePanelStyle merge(AppMessagePanelStyle? other) {
    return AppMessagePanelStyle(
      padding: other?.padding ?? padding,
      iconSize: other?.iconSize ?? iconSize,
      iconColor: other?.iconColor ?? iconColor,
      iconBackgroundColor: other?.iconBackgroundColor ?? iconBackgroundColor,
      iconBackgroundSize: other?.iconBackgroundSize ?? iconBackgroundSize,
      illustrationHeight: other?.illustrationHeight ?? illustrationHeight,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ?? other?.titleTextStyle,
      messageTextStyle:
          messageTextStyle?.merge(other?.messageTextStyle) ??
          other?.messageTextStyle,
      spacing: other?.spacing ?? spacing,
      actionSpacing: other?.actionSpacing ?? actionSpacing,
    );
  }
}
