import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../status_badge/app_status_badge.dart';
import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// Progress of one item in an ordered sequence.
enum AppStepState { upcoming, current, done }

/// A number in a ring, replaced by a check when the step is complete.
class AppStepMarker extends StatelessWidget {
  const AppStepMarker({
    super.key,
    required this.state,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  final AppStepState state;
  final Widget child;
  final String? semanticLabel;
  final AppStepMarkerStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppStepMarkerStyle.of(context).merge(this.style);
    final done = state == AppStepState.done;
    final upcoming = state == AppStepState.upcoming;
    final color = upcoming ? style.upcomingColor : style.currentColor;

    return AppStatusBadge(
      semanticLabel: semanticLabel,
      style: AppStatusBadgeStyle(
        radius: style.size! / 2,
        iconSize: style.size! * .65,
        color: done ? style.doneForegroundColor : color,
        backgroundColor: done ? style.doneColor : style.backgroundColor,
      ),
      child: done
          ? const Icon(material.Icons.check)
          : Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: upcoming
                      ? style.upcomingBorderColor!
                      : style.currentBorderColor!,
                ),
              ),
              padding: const EdgeInsets.all(AppSpacing.space2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: DefaultTextStyle.merge(
                  style: style.textStyle!.copyWith(color: color),
                  child: child,
                ),
              ),
            ),
    );
  }
}

@immutable
class AppStepMarkerStyle {
  const AppStepMarkerStyle({
    this.size,
    this.textStyle,
    this.backgroundColor,
    this.upcomingBorderColor,
    this.upcomingColor,
    this.currentBorderColor,
    this.currentColor,
    this.doneColor,
    this.doneForegroundColor,
  });

  static AppStepMarkerStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppStepMarkerStyle(
      size: 28,
      textStyle: theme.typography.label.copyWith(fontWeight: FontWeight.w600),
      backgroundColor: theme.colors.surface,
      upcomingBorderColor: theme.colors.outlineStrong,
      upcomingColor: theme.colors.onSurfaceMuted,
      currentBorderColor: theme.colors.accent,
      currentColor: theme.colors.accent,
      doneColor: theme.colors.accent,
      doneForegroundColor: theme.colors.onAccent,
    ).merge(theme.stepMarkerStyle);
  }

  final double? size;
  final TextStyle? textStyle;
  final Color? backgroundColor;
  final Color? upcomingBorderColor;
  final Color? upcomingColor;
  final Color? currentBorderColor;
  final Color? currentColor;
  final Color? doneColor;
  final Color? doneForegroundColor;

  AppStepMarkerStyle merge(AppStepMarkerStyle? other) {
    return AppStepMarkerStyle(
      size: other?.size ?? size,
      textStyle:
          textStyle?.merge(other?.textStyle) ?? other?.textStyle ?? textStyle,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      upcomingBorderColor: other?.upcomingBorderColor ?? upcomingBorderColor,
      upcomingColor: other?.upcomingColor ?? upcomingColor,
      currentBorderColor: other?.currentBorderColor ?? currentBorderColor,
      currentColor: other?.currentColor ?? currentColor,
      doneColor: other?.doneColor ?? doneColor,
      doneForegroundColor: other?.doneForegroundColor ?? doneForegroundColor,
    );
  }
}
