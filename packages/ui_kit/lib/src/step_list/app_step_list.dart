import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../step_marker/app_step_marker.dart';
import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// One entry. The optional action remains independent of the row tap.
@immutable
class AppStep {
  const AppStep({
    required this.state,
    required this.title,
    this.subtitle,
    this.action,
    this.onTap,
    this.markerStyle,
    this.semanticLabel,
  });

  final AppStepState state;
  final Widget title;
  final Widget? subtitle;

  /// Stretches across the full list width below the marker and text.
  final Widget? action;
  final VoidCallback? onTap;
  final AppStepMarkerStyle? markerStyle;

  /// Localized position and state, read in place of the visual marker.
  final String? semanticLabel;
}

/// An ordered list. The caller decides which steps are current or complete.
class AppStepList extends StatelessWidget {
  const AppStepList({
    super.key,
    required this.steps,
    this.semanticLabel,
    this.style,
  });

  final List<AppStep> steps;
  final String? semanticLabel;
  final AppStepListStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppStepListStyle.of(context).merge(this.style);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, step) in steps.indexed) ...[
            if (index > 0)
              ColoredBox(
                color: style.dividerColor!,
                child: const SizedBox(height: AppLayout.hairline),
              ),
            _StepRow(number: index + 1, step: step, style: style),
          ],
        ],
      ),
    );
  }
}

@immutable
class AppStepListStyle {
  const AppStepListStyle({
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.mutedColor,
    this.dividerColor,
    this.spacing,
  });

  static AppStepListStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppStepListStyle(
      titleTextStyle: theme.typography.bodyLarge.copyWith(
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: theme.colors.onSurface,
      ),
      subtitleTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: theme.colors.onSurfaceMuted,
      ),
      mutedColor: theme.colors.onSurfaceMuted,
      dividerColor: theme.colors.outline,
      spacing: AppSpacing.space12,
    ).merge(theme.stepListStyle);
  }

  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final Color? mutedColor;
  final Color? dividerColor;
  final double? spacing;

  AppStepListStyle merge(AppStepListStyle? other) {
    return AppStepListStyle(
      titleTextStyle:
          titleTextStyle?.merge(other?.titleTextStyle) ??
          other?.titleTextStyle ??
          titleTextStyle,
      subtitleTextStyle:
          subtitleTextStyle?.merge(other?.subtitleTextStyle) ??
          other?.subtitleTextStyle ??
          subtitleTextStyle,
      mutedColor: other?.mutedColor ?? mutedColor,
      dividerColor: other?.dividerColor ?? dividerColor,
      spacing: other?.spacing ?? spacing,
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.style,
  });

  final int number;
  final AppStep step;
  final AppStepListStyle style;

  @override
  Widget build(BuildContext context) {
    final titleStyle = step.state == AppStepState.current
        ? style.titleTextStyle
        : style.titleTextStyle!.copyWith(color: style.mutedColor);
    final content = MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStepMarker(
            state: step.state,
            style: step.markerStyle,
            semanticLabel: step.semanticLabel,
            child: Text('$number'),
          ),
          SizedBox(width: style.spacing),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DefaultTextStyle.merge(style: titleStyle, child: step.title),
                if (step.subtitle case final subtitle?) ...[
                  const SizedBox(height: AppSpacing.space2),
                  DefaultTextStyle.merge(
                    style: style.subtitleTextStyle,
                    child: subtitle,
                  ),
                ],
              ],
            ),
          ),
          if (step.onTap != null)
            Icon(
              material.Icons.chevron_right,
              size: 20,
              color: style.mutedColor,
            ),
        ],
      ),
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppLayout.minTouchTarget),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: style.spacing!),
        child: content,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.onTap == null)
          row
        else
          Semantics(
            button: true,
            child: material.Material(
              type: material.MaterialType.transparency,
              child: material.InkWell(onTap: step.onTap, child: row),
            ),
          ),
        if (step.action case final action?)
          Padding(
            padding: EdgeInsets.only(bottom: style.spacing!),
            child: action,
          ),
      ],
    );
  }
}
