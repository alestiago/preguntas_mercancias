import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// What an [AppChoiceTile] shows about its choice.
enum AppChoiceState {
  /// Not chosen.
  idle,

  /// Chosen, with no verdict yet.
  selected,

  /// Shown to be right.
  correct,

  /// Chosen and shown to be wrong.
  incorrect,
}

/// One choice among several, such as an answer or a simulacro preset.
///
/// A [marker], usually a letter, goes in a circle before the content. Without
/// one, the tile shows a radio button.
class AppChoiceTile extends StatelessWidget {
  const AppChoiceTile({
    super.key,
    this.marker,
    required this.child,
    this.trailing,
    this.state = AppChoiceState.idle,
    this.onTap,
    this.semanticLabel,
    this.style,
  });

  /// Usually a letter, such as `Text('A')`.
  final Widget? marker;
  final Widget child;

  /// Usually an icon, colored by [state], such as a check for a correct one.
  final Widget? trailing;
  final AppChoiceState state;

  /// Null makes the tile read-only, as after an answer.
  final VoidCallback? onTap;

  /// Read by screen readers instead of the marker and the content.
  final String? semanticLabel;
  final AppChoiceTileStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppChoiceTileStyle.of(context).merge(this.style);
    final (:border, :background, :accent) = _colorsOf(style, state);
    final idle = state == AppChoiceState.idle;

    Widget content = Padding(
      padding: style.padding!,
      child: Row(
        children: [
          if (marker case final marker?)
            _Marker(idle: idle, accent: accent, style: style, child: marker)
          else
            _Radio(idle: idle, accent: accent, style: style),
          SizedBox(width: style.markerSpacing),
          Expanded(
            child: DefaultTextStyle.merge(style: style.textStyle, child: child),
          ),
          if (trailing case final trailing?) ...[
            const SizedBox(width: AppSpacing.space8),
            IconTheme.merge(
              data: IconThemeData(color: accent, size: 20),
              child: trailing,
            ),
          ],
        ],
      ),
    );
    if (semanticLabel case final semanticLabel?) {
      content = Semantics(
        label: semanticLabel,
        child: ExcludeSemantics(child: content),
      );
    }

    return Semantics(
      button: onTap != null,
      selected: !idle,
      child: material.Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: style.borderRadius!,
          side: BorderSide(
            color: border,
            width: idle ? AppLayout.hairline : style.selectedBorderWidth!,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: material.InkWell(onTap: onTap, child: content),
      ),
    );
  }

  /// The outline, the fill and the color of the marker and trailing icon of
  /// a tile in [state].
  static ({Color border, Color background, Color accent}) _colorsOf(
    AppChoiceTileStyle style,
    AppChoiceState state,
  ) {
    return switch (state) {
      AppChoiceState.idle => (
        border: style.borderColor!,
        background: style.backgroundColor!,
        accent: style.markerForegroundColor!,
      ),
      AppChoiceState.selected => (
        border: style.selectedColor!,
        background: style.backgroundColor!,
        accent: style.selectedColor!,
      ),
      AppChoiceState.correct => (
        border: style.correctColor!,
        background: style.correctBackgroundColor!,
        accent: style.correctColor!,
      ),
      AppChoiceState.incorrect => (
        border: style.incorrectColor!,
        background: style.incorrectBackgroundColor!,
        accent: style.incorrectColor!,
      ),
    };
  }
}

/// A circle with the tile's marker, such as a letter, filled with [accent]
/// unless [idle].
class _Marker extends StatelessWidget {
  const _Marker({
    required this.idle,
    required this.accent,
    required this.style,
    required this.child,
  });

  final bool idle;
  final Color accent;
  final AppChoiceTileStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = style.markerSize!;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: idle ? style.backgroundColor : accent,
        border: idle ? Border.all(color: style.borderColor!, width: 1.5) : null,
      ),
      child: DefaultTextStyle.merge(
        style: style.markerTextStyle!.copyWith(
          color: idle
              ? style.markerForegroundColor
              : style.markerSelectedForegroundColor,
        ),
        child: child,
      ),
    );
  }
}

/// A radio button, for a tile without a marker. Its dot shows unless [idle].
class _Radio extends StatelessWidget {
  const _Radio({required this.idle, required this.accent, required this.style});

  final bool idle;
  final Color accent;
  final AppChoiceTileStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: idle ? style.radioColor! : accent,
          width: 1.5,
        ),
      ),
      child: idle
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
    );
  }
}

@immutable
class AppChoiceTileStyle {
  const AppChoiceTileStyle({
    this.backgroundColor,
    this.borderColor,
    this.selectedColor,
    this.correctColor,
    this.correctBackgroundColor,
    this.incorrectColor,
    this.incorrectBackgroundColor,
    this.radioColor,
    this.markerForegroundColor,
    this.markerSelectedForegroundColor,
    this.selectedBorderWidth,
    this.borderRadius,
    this.padding,
    this.markerSize,
    this.markerSpacing,
    this.markerTextStyle,
    this.textStyle,
  });

  /// The style that the theme gives to every [AppChoiceTile].
  static AppChoiceTileStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).choiceTileStyle);
  }

  static AppChoiceTileStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppChoiceTileStyle(
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      selectedColor: colors.accent,
      correctColor: colors.correct,
      correctBackgroundColor: colors.correctContainer,
      incorrectColor: colors.incorrect,
      incorrectBackgroundColor: colors.incorrectContainer,
      radioColor: colors.outlineStrong,
      markerForegroundColor: colors.onSurfaceMuted,
      markerSelectedForegroundColor: colors.surface,
      selectedBorderWidth: 1.5,
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      markerSize: 28,
      markerSpacing: AppSpacing.space12,
      markerTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w600,
      ),
      textStyle: theme.typography.body.copyWith(color: colors.onSurface),
    );
  }

  final Color? backgroundColor;

  /// The outline of an idle choice, and of its marker.
  final Color? borderColor;

  /// The outline and marker of a selected choice.
  final Color? selectedColor;
  final Color? correctColor;
  final Color? correctBackgroundColor;
  final Color? incorrectColor;
  final Color? incorrectBackgroundColor;

  /// The radio button of an idle choice without a marker.
  final Color? radioColor;

  /// The marker's text on an idle choice.
  final Color? markerForegroundColor;

  /// The marker's text on a filled marker.
  final Color? markerSelectedForegroundColor;
  final double? selectedBorderWidth;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? markerSize;

  /// Space between the marker and the content.
  final double? markerSpacing;
  final TextStyle? markerTextStyle;
  final TextStyle? textStyle;

  AppChoiceTileStyle merge(AppChoiceTileStyle? other) {
    return AppChoiceTileStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderColor: other?.borderColor ?? borderColor,
      selectedColor: other?.selectedColor ?? selectedColor,
      correctColor: other?.correctColor ?? correctColor,
      correctBackgroundColor:
          other?.correctBackgroundColor ?? correctBackgroundColor,
      incorrectColor: other?.incorrectColor ?? incorrectColor,
      incorrectBackgroundColor:
          other?.incorrectBackgroundColor ?? incorrectBackgroundColor,
      radioColor: other?.radioColor ?? radioColor,
      markerForegroundColor:
          other?.markerForegroundColor ?? markerForegroundColor,
      markerSelectedForegroundColor:
          other?.markerSelectedForegroundColor ?? markerSelectedForegroundColor,
      selectedBorderWidth: other?.selectedBorderWidth ?? selectedBorderWidth,
      borderRadius: other?.borderRadius ?? borderRadius,
      padding: other?.padding ?? padding,
      markerSize: other?.markerSize ?? markerSize,
      markerSpacing: other?.markerSpacing ?? markerSpacing,
      markerTextStyle:
          markerTextStyle?.merge(other?.markerTextStyle) ??
          other?.markerTextStyle,
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
    );
  }
}
