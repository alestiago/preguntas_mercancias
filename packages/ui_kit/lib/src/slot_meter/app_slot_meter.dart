import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A fixed number of discrete slots, filled from the leading edge.
class AppSlotMeter extends StatelessWidget {
  const AppSlotMeter({
    super.key,
    required this.count,
    required this.filled,
    this.semanticLabel,
    this.style,
  }) : assert(count > 0),
       assert(filled >= 0 && filled <= count);

  final int count;
  final int filled;
  final String? semanticLabel;
  final AppSlotMeterStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppSlotMeterStyle.of(context).merge(this.style);
    return Semantics(
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep the slots visible even when the requested gaps exceed the width.
          final gap = style.gap!
              .clamp(0.0, constraints.maxWidth / (2 * count))
              .toDouble();
          return Row(
            spacing: gap,
            children: [
              for (var index = 0; index < count; index++)
                Expanded(
                  child: Container(
                    height: style.height,
                    decoration: BoxDecoration(
                      color: index < filled
                          ? style.filledColor
                          : style.emptyColor,
                      borderRadius: BorderRadius.circular(AppLayout.pillRadius),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

@immutable
class AppSlotMeterStyle {
  const AppSlotMeterStyle({
    this.filledColor,
    this.emptyColor,
    this.height,
    this.gap,
  });

  static AppSlotMeterStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppSlotMeterStyle(
      filledColor: theme.colors.accent,
      emptyColor: theme.colors.track,
      height: AppSpacing.space8,
      gap: AppSpacing.space4,
    ).merge(theme.slotMeterStyle);
  }

  final Color? filledColor;
  final Color? emptyColor;
  final double? height;
  final double? gap;

  AppSlotMeterStyle merge(AppSlotMeterStyle? other) {
    return AppSlotMeterStyle(
      filledColor: other?.filledColor ?? filledColor,
      emptyColor: other?.emptyColor ?? emptyColor,
      height: other?.height ?? height,
      gap: other?.gap ?? gap,
    );
  }
}
