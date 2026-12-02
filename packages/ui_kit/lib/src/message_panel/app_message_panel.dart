import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';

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
    final style = AppMessagePanelStyle.of(context).merge(this.style);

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

  /// The style that the theme gives to every [AppMessagePanel].
  static AppMessagePanelStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).messagePanelStyle);
  }

  static AppMessagePanelStyle _defaultsOf(BuildContext context) {
    return AppMessagePanelStyle(
      padding: const EdgeInsets.all(24),
      iconSize: 42,
      iconColor: UiKitTheme.of(context).colors.onSurfaceVariant,
      messageTextStyle: material.Theme.of(context).textTheme.titleMedium,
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
