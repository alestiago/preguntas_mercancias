import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// The number an [AppNumberStepper] shows, the range it stays in, and how much
/// each of its buttons moves it.
@immutable
final class AppNumberStepperValue {
  AppNumberStepperValue({
    required this.value,
    required this.range,
    this.step = 1,
  }) : assert(step > 0, 'step must be above zero.'),
       assert(range.contains(value), 'value must be within range.');

  final double value;
  final ClosedRange<double> range;

  /// How much each button adds or takes away, such as 0.25. A press that
  /// would leave [range] stops at its bound.
  final double step;

  bool get canDecrement => value > range.min;
  bool get canIncrement => value < range.max;

  /// [value] less [step], or [range]'s min if that is below it.
  double get decremented => _offsetBy(-step);

  /// [value] plus [step], or [range]'s max if that is above it.
  double get incremented => _offsetBy(step);

  /// Without the binary rounding error of decimal steps: 0.2 plus 0.1 is 0.3,
  /// not 0.30000000000000004.
  double _offsetBy(double delta) {
    return double.parse(range.clamp(value + delta).toStringAsFixed(10));
  }

  @override
  bool operator ==(Object other) {
    return other is AppNumberStepperValue &&
        other.value == value &&
        other.range == range &&
        other.step == step;
  }

  @override
  int get hashCode => Object.hash(value, range, step);

  @override
  String toString() => 'AppNumberStepperValue($value in $range by $step)';
}

/// A number with buttons that lower and raise it, as its [value] says.
class AppNumberStepper extends StatelessWidget {
  const AppNumberStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.decrementIcon,
    required this.incrementIcon,
    this.valueLabel,
    this.semanticLabel,
    this.style,
  });

  final AppNumberStepperValue value;

  /// Called with the new number when a button is pressed.
  final ValueChanged<double> onChanged;

  /// Usually an [Icon] with a semantic label, such as "Menos".
  final Widget decrementIcon;

  /// Usually an [Icon] with a semantic label, such as "Más".
  final Widget incrementIcon;

  /// Shown in place of the number, usually a [Text] that formats it for the
  /// reader, such as "−0,25". Screen readers read it after [semanticLabel].
  ///
  /// When null, the number is shown with a point before its decimals, and
  /// without decimals when it is whole.
  final Widget? valueLabel;

  /// Read by screen readers before the value, such as "Número de preguntas".
  final String? semanticLabel;
  final AppNumberStepperStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppNumberStepperStyle.of(context).merge(this.style);
    final border = BorderSide(color: style.borderColor!);
    final radius = BorderRadius.circular(AppLayout.controlRadius);

    Widget button(Widget icon, double? next) {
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

    final valueLabel = this.valueLabel;
    final box = Container(
      height: style.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: style.backgroundColor,
        border: Border.fromBorderSide(border),
        borderRadius: radius,
      ),
      child: DefaultTextStyle.merge(
        style: style.valueTextStyle,
        maxLines: 1,
        child: valueLabel ?? Text(_describe(value.value)),
      ),
    );

    return Row(
      children: [
        button(decrementIcon, value.canDecrement ? value.decremented : null),
        const SizedBox(width: AppSpacing.space8),
        Expanded(
          child: Semantics(
            container: true,
            label: semanticLabel,
            value: valueLabel == null ? _describe(value.value) : null,
            child: valueLabel == null ? ExcludeSemantics(child: box) : box,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        button(incrementIcon, value.canIncrement ? value.incremented : null),
      ],
    );
  }

  static String _describe(double number) {
    return number == number.roundToDouble()
        ? number.toStringAsFixed(0)
        : '$number';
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
