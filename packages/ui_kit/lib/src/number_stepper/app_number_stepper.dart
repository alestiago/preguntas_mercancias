import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A whole number between [min] and [max], with buttons to lower and raise it.
class AppNumberStepper extends StatelessWidget {
  const AppNumberStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.decrementIcon,
    required this.incrementIcon,
    this.semanticLabel,
    this.style,
  }) : assert(min <= max, 'min cannot be above max.');

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  /// Usually an [Icon] with a semantic label, such as "Menos".
  final Widget decrementIcon;

  /// Usually an [Icon] with a semantic label, such as "Más".
  final Widget incrementIcon;

  /// Read by screen readers before the value, such as "Número de preguntas".
  final String? semanticLabel;
  final AppNumberStepperStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppNumberStepperStyle.of(context).merge(this.style);
    final border = BorderSide(color: style.borderColor!);
    final radius = BorderRadius.circular(AppLayout.controlRadius);

    Widget button(Widget icon, int? next) {
      return Semantics(
        button: true,
        enabled: next != null,
        child: material.Material(
          color: style.backgroundColor,
          shape: RoundedRectangleBorder(borderRadius: radius, side: border),
          clipBehavior: Clip.antiAlias,
          child: material.InkWell(
            onTap: next == null ? null : () => onChanged(next),
            child: SizedBox.square(
              dimension: style.height,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: 20,
                  color: next == null
                      ? style.disabledIconColor
                      : style.iconColor,
                ),
                child: Center(
                  child: next == null ? ExcludeSemantics(child: icon) : icon,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(decrementIcon, value > min ? value - 1 : null),
        const SizedBox(width: AppSpacing.space8),
        Expanded(
          child: Semantics(
            label: semanticLabel,
            value: '$value',
            child: ExcludeSemantics(
              child: Container(
                height: style.height,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.backgroundColor,
                  border: Border.fromBorderSide(border),
                  borderRadius: radius,
                ),
                child: Text('$value', style: style.valueTextStyle),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        button(incrementIcon, value < max ? value + 1 : null),
      ],
    );
  }
}

@immutable
class AppNumberStepperStyle {
  const AppNumberStepperStyle({
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.disabledIconColor,
    this.valueTextStyle,
    this.height,
  });

  /// The style that the theme gives to every [AppNumberStepper].
  static AppNumberStepperStyle of(BuildContext context) {
    return _defaultsOf(context)
        .merge(UiKitTheme.of(context).numberStepperStyle);
  }

  static AppNumberStepperStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppNumberStepperStyle(
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      iconColor: colors.onSurface,
      disabledIconColor: colors.outlineStrong,
      valueTextStyle: theme.typography.body.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      height: 48,
    );
  }

  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final Color? disabledIconColor;
  final TextStyle? valueTextStyle;
  final double? height;

  AppNumberStepperStyle merge(AppNumberStepperStyle? other) {
    return AppNumberStepperStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderColor: other?.borderColor ?? borderColor,
      iconColor: other?.iconColor ?? iconColor,
      disabledIconColor: other?.disabledIconColor ?? disabledIconColor,
      valueTextStyle:
          valueTextStyle?.merge(other?.valueTextStyle) ?? other?.valueTextStyle,
      height: other?.height ?? height,
    );
  }
}
