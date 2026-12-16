import 'package:flutter/widgets.dart';

import '../content_frame/app_content_frame.dart';
import '../status_badge/app_status_badge.dart';
import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A full-height result with scrollable content and bottom actions.
/// Place inside a bounded page body.
class AppOutcomeLayout extends StatelessWidget {
  const AppOutcomeLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.details,
    required this.primaryAction,
    this.secondaryAction,
    this.style,
  });

  final Widget icon;
  final Widget title;
  final Widget message;
  final Widget? details;
  final Widget primaryAction;
  final Widget? secondaryAction;
  final AppOutcomeLayoutStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppOutcomeLayoutStyle.of(context).merge(this.style);
    return SafeArea(
      child: AppContentFrame(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    primary: false,
                    padding: style.contentPadding!,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppStatusBadge(
                          style: AppStatusBadgeStyle(
                            radius: 26,
                            iconSize: 28,
                            color: style.iconColor,
                            backgroundColor: style.iconBackgroundColor,
                          ),
                          child: icon,
                        ),
                        const SizedBox(height: AppSpacing.space20),
                        Semantics(
                          header: true,
                          child: DefaultTextStyle.merge(
                            style: style.titleTextStyle,
                            child: title,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space12),
                        DefaultTextStyle.merge(
                          style: style.messageTextStyle,
                          child: message,
                        ),
                        if (details case final details?) ...[
                          const SizedBox(height: AppSpacing.space20),
                          details,
                        ],
                      ],
                    ),
                  ),
                ),
                // Keep both areas reachable in landscape and at large text sizes.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * .6,
                  ),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: style.actionPadding!,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.space8,
                      children: [primaryAction, ?secondaryAction],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

@immutable
class AppOutcomeLayoutStyle {
  const AppOutcomeLayoutStyle({
    this.iconBackgroundColor,
    this.iconColor,
    this.titleTextStyle,
    this.messageTextStyle,
    this.contentPadding,
    this.actionPadding,
  });

  static AppOutcomeLayoutStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppOutcomeLayoutStyle(
      iconBackgroundColor: theme.colors.accentContainer,
      iconColor: theme.colors.onAccentContainer,
      titleTextStyle: theme.typography.heading.copyWith(
        fontSize: 22,
        color: theme.colors.onSurface,
      ),
      messageTextStyle: theme.typography.bodyLarge.copyWith(
        color: theme.colors.onSurfaceMuted,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        AppLayout.pageHorizontalInset,
        AppSpacing.space32,
        AppLayout.pageHorizontalInset,
        AppSpacing.space16,
      ),
      actionPadding: const EdgeInsets.fromLTRB(
        AppLayout.pageHorizontalInset,
        AppSpacing.space12,
        AppLayout.pageHorizontalInset,
        AppSpacing.space20,
      ),
    ).merge(theme.outcomeLayoutStyle);
  }

  final Color? iconBackgroundColor;
  final Color? iconColor;
  final TextStyle? titleTextStyle;
  final TextStyle? messageTextStyle;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? actionPadding;

  AppOutcomeLayoutStyle merge(AppOutcomeLayoutStyle? other) {
    return AppOutcomeLayoutStyle(
      iconBackgroundColor: other?.iconBackgroundColor ?? iconBackgroundColor,
      iconColor: other?.iconColor ?? iconColor,
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ??
          other?.titleTextStyle ??
          titleTextStyle,
      messageTextStyle:
          messageTextStyle?.merge(other?.messageTextStyle) ??
          other?.messageTextStyle ??
          messageTextStyle,
      contentPadding: other?.contentPadding ?? contentPadding,
      actionPadding: other?.actionPadding ?? actionPadding,
    );
  }
}
