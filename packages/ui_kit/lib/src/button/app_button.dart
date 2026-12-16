import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// How much a button stands out among the actions around it.
enum AppButtonKind {
  /// The main action of a screen or a dialog. One per screen.
  primary,

  /// An outlined alternative to the primary action.
  secondary,

  /// A text-only action, such as "Cancelar".
  quiet,

  /// A text-only action that destroys something, such as "Descartar".
  danger,
}

/// A button with a label and optional icons before and after it.
///
/// It is as wide as its content, or as wide as its parent when the parent
/// stretches it, as a [Column] with [CrossAxisAlignment.stretch] does.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.leading,
    this.trailing,
    this.style,
  });

  /// The label, usually a [Text].
  final Widget child;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppButtonKind kind;

  /// Usually an [Icon], before the label.
  final Widget? leading;

  /// Usually an [Icon], after the label.
  final Widget? trailing;
  final AppButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppButtonStyle.of(context, kind).merge(this.style);
    final enabled = onPressed != null;
    final foreground = enabled
        ? style.foregroundColor!
        : style.disabledForegroundColor!;
    final background = enabled
        ? style.backgroundColor
        : style.disabledBackgroundColor;
    final shape = RoundedRectangleBorder(
      borderRadius: style.borderRadius!,
      side: style.side ?? BorderSide.none,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: material.Material(
        color: background ?? const Color(0x00000000),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: material.InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: style.height!),
            child: Padding(
              padding: style.padding!,
              child: IconTheme.merge(
                data: IconThemeData(size: style.iconSize, color: foreground),
                child: DefaultTextStyle.merge(
                  style: style.textStyle!.copyWith(color: foreground),
                  textAlign: TextAlign.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leading case final leading?) ...[
                        leading,
                        SizedBox(width: style.iconSpacing),
                      ],
                      Flexible(child: child),
                      if (trailing case final trailing?) ...[
                        SizedBox(width: style.iconSpacing),
                        trailing,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
class AppButtonStyle {
  const AppButtonStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.side,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.iconSize,
    this.iconSpacing,
  });

  /// The style that the theme gives to every [AppButton] of [kind].
  ///
  /// The theme's `buttonStyle` applies to every kind, so it suits shared
  /// properties such as the shape or the text style.
  static AppButtonStyle of(
    BuildContext context, [
    AppButtonKind kind = AppButtonKind.primary,
  ]) {
    return _defaultsOf(context, kind).merge(UiKitTheme.of(context).buttonStyle);
  }

  /// For inline actions and pairs of buttons.
  static AppButtonStyle compact(BuildContext context) => AppButtonStyle(
    height: AppLayout.minTouchTarget,
    padding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: AppSpacing.space8,
    ),
    textStyle: UiKitTheme.of(context).typography.body
        .copyWith(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.2),
  );

  /// Destructive label and icons, retaining the chosen button's outline.
  static AppButtonStyle destructive(BuildContext context) =>
      AppButtonStyle(foregroundColor: UiKitTheme.of(context).colors.incorrect);

  static AppButtonStyle _defaultsOf(BuildContext context, AppButtonKind kind) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final base = AppButtonStyle(
      disabledForegroundColor: colors.onSurfaceMuted,
      borderRadius: BorderRadius.circular(AppLayout.controlRadius),
      height: AppLayout.controlHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space8,
      ),
      textStyle: theme.typography.body.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      iconSize: 18,
      iconSpacing: AppSpacing.space8,
    );
    return switch (kind) {
      AppButtonKind.primary => base.merge(
        AppButtonStyle(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          disabledBackgroundColor: colors.track,
        ),
      ),
      AppButtonKind.secondary => base.merge(
        AppButtonStyle(
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
          disabledBackgroundColor: colors.surface,
          side: BorderSide(color: colors.outline),
        ),
      ),
      AppButtonKind.quiet => base.merge(
        AppButtonStyle(
          foregroundColor: colors.accent,
          height: AppLayout.minTouchTarget,
        ),
      ),
      AppButtonKind.danger =>
        base
            .merge(destructive(context))
            .merge(const AppButtonStyle(height: AppLayout.minTouchTarget)),
    };
  }

  /// Null for no fill.
  final Color? backgroundColor;

  /// The label and the icons.
  final Color? foregroundColor;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;

  /// The outline. Null or [BorderSide.none] for no outline.
  final BorderSide? side;
  final BorderRadius? borderRadius;

  /// The minimum height. Large text makes the button taller.
  final double? height;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final double? iconSize;

  /// Space between an icon and the label.
  final double? iconSpacing;

  AppButtonStyle merge(AppButtonStyle? other) {
    return AppButtonStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      foregroundColor: other?.foregroundColor ?? foregroundColor,
      disabledBackgroundColor:
          other?.disabledBackgroundColor ?? disabledBackgroundColor,
      disabledForegroundColor:
          other?.disabledForegroundColor ?? disabledForegroundColor,
      side: other?.side ?? side,
      borderRadius: other?.borderRadius ?? borderRadius,
      height: other?.height ?? height,
      padding: other?.padding ?? padding,
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      iconSize: other?.iconSize ?? iconSize,
      iconSpacing: other?.iconSpacing ?? iconSpacing,
    );
  }
}
