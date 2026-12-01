import 'package:flutter/material.dart';

/// A centered message with an icon and an optional action, for empty and
/// failure states.
class AppMessagePanel extends StatelessWidget {
  const AppMessagePanel({
    super.key,
    required this.icon,
    required this.message,
    this.action,
    this.style,
  });

  final Widget icon;
  final Widget message;

  /// Usually a button.
  final Widget? action;
  final AppMessagePanelStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppMessagePanelStyle.defaultsOf(context).merge(this.style);

    return Center(
      child: Padding(
        padding: style.padding!,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme.merge(
              data: IconThemeData(size: style.iconSize, color: style.iconColor),
              child: icon,
            ),
            SizedBox(height: style.messageSpacing),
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
    this.messageTextStyle,
    this.messageSpacing,
    this.actionSpacing,
  });

  static AppMessagePanelStyle defaultsOf(BuildContext context) {
    final theme = Theme.of(context);
    return AppMessagePanelStyle(
      padding: const EdgeInsets.all(24),
      iconSize: 42,
      iconColor: theme.colorScheme.onSurfaceVariant,
      messageTextStyle: theme.textTheme.titleMedium,
      messageSpacing: 14,
      actionSpacing: 18,
    );
  }

  final EdgeInsetsGeometry? padding;
  final double? iconSize;
  final Color? iconColor;
  final TextStyle? messageTextStyle;

  /// Space between the icon and the message.
  final double? messageSpacing;

  /// Space between the message and the action.
  final double? actionSpacing;

  AppMessagePanelStyle merge(AppMessagePanelStyle? other) {
    return AppMessagePanelStyle(
      padding: other?.padding ?? padding,
      iconSize: other?.iconSize ?? iconSize,
      iconColor: other?.iconColor ?? iconColor,
      messageTextStyle:
          messageTextStyle?.merge(other?.messageTextStyle) ??
          other?.messageTextStyle,
      messageSpacing: other?.messageSpacing ?? messageSpacing,
      actionSpacing: other?.actionSpacing ?? actionSpacing,
    );
  }
}
