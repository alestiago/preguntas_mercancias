import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// Where the user is in a short sequence, such as onboarding: one dot per
/// step, with the current one drawn as a wider pill.
class AppStepIndicator extends StatelessWidget {
  const AppStepIndicator({
    super.key,
    required this.count,
    required this.current,
    this.semanticLabel,
    this.style,
  }) : assert(current >= 0 && current < count, 'current must be a step.');

  final int count;

  /// The current step, from 0.
  final int current;

  /// Read by screen readers, such as "Paso 1 de 4".
  final String? semanticLabel;
  final AppStepIndicatorStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppStepIndicatorStyle.of(context).merge(this.style);

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var step = 0; step < count; step++) ...[
              if (step > 0) SizedBox(width: style.spacing),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: step == current ? style.currentWidth : style.dotSize,
                height: style.dotSize,
                decoration: BoxDecoration(
                  color: step == current ? style.currentColor : style.color,
                  borderRadius: BorderRadius.circular(AppLayout.pillRadius),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

@immutable
class AppStepIndicatorStyle {
  const AppStepIndicatorStyle({
    this.color,
    this.currentColor,
    this.dotSize,
    this.currentWidth,
    this.spacing,
  });

  /// The style that the theme gives to every [AppStepIndicator].
  static AppStepIndicatorStyle of(BuildContext context) {
    return _defaultsOf(context)
        .merge(UiKitTheme.of(context).stepIndicatorStyle);
  }

  static AppStepIndicatorStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppStepIndicatorStyle(
      color: colors.track,
      currentColor: colors.accent,
      dotSize: 6,
      currentWidth: 22,
      spacing: 6,
    );
  }

  /// The color of the other steps.
  final Color? color;
  final Color? currentColor;
  final double? dotSize;
  final double? currentWidth;
  final double? spacing;

  AppStepIndicatorStyle merge(AppStepIndicatorStyle? other) {
    return AppStepIndicatorStyle(
      color: other?.color ?? color,
      currentColor: other?.currentColor ?? currentColor,
      dotSize: other?.dotSize ?? dotSize,
      currentWidth: other?.currentWidth ?? currentWidth,
      spacing: other?.spacing ?? spacing,
    );
  }
}
