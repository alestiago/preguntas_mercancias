import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appSlotMeterComponent = WidgetbookComponent(
  name: 'AppSlotMeter',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final count = context.knobs.int.slider(
          label: 'Slots',
          initialValue: 3,
          min: 1,
          max: 10,
        );
        final filled = context.knobs.int
            .slider(label: 'Filled', initialValue: 2, max: 10)
            .clamp(0, count);
        return UseCaseFrame(
          builder: (_) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              spacing: 12,
              children: [
                Text('Sesiones abiertas · $filled de $count'),
                AppSlotMeter(count: count, filled: filled),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final height = context.knobs.double.slider(
          label: 'Style: height',
          initialValue: 8,
          min: 4,
          max: 20,
        );
        final gap = context.knobs.double.slider(
          label: 'Style: gap',
          initialValue: 6,
          max: 16,
        );
        return UseCaseFrame(
          builder: (context) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              spacing: 16,
              children: [
                for (var filled = 0; filled <= 3; filled++)
                  AppSlotMeter(
                    count: 3,
                    filled: filled,
                    semanticLabel: '$filled de 3',
                    style: AppSlotMeterStyle(
                      height: height,
                      gap: gap,
                      filledColor: filled == 3
                          ? UiKitTheme.of(context).colors.review
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  ],
);
