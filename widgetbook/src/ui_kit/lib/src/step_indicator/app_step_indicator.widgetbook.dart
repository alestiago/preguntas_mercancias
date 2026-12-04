import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appStepIndicatorComponent = WidgetbookComponent(
  name: 'AppStepIndicator',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final current = context.knobs.int.slider(
          label: 'Current step',
          initialValue: 0,
          max: 3,
        );

        return UseCaseFrame(
          builder: (_) => AppStepIndicator(count: 4, current: current),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppStepIndicatorStyle(
          currentColor: context.knobs.color(
            label: 'Style: current color',
            initialValue: Colors.indigo,
          ),
          dotSize: context.knobs.double.slider(
            label: 'Style: dot size',
            initialValue: 10,
            min: 4,
            max: 16,
          ),
          currentWidth: 32,
        );

        return UseCaseFrame(
          builder: (_) => AppStepIndicator(count: 4, current: 1, style: style),
        );
      },
    ),
  ],
);
