import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appLoadingIndicatorComponent = WidgetbookComponent(
  name: 'AppLoadingIndicator',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (_) => UseCaseFrame(builder: (_) => const AppLoadingIndicator()),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppLoadingIndicatorStyle(
          dimension: context.knobs.double.slider(
            label: 'Style: dimension',
            initialValue: 64,
            min: 16,
            max: 120,
          ),
          strokeWidth: context.knobs.double.slider(
            label: 'Style: stroke width',
            initialValue: 6,
            min: 1,
            max: 12,
          ),
          color: context.knobs.color(
            label: 'Style: color',
            initialValue: Colors.indigo,
          ),
        );

        return UseCaseFrame(builder: (_) => AppLoadingIndicator(style: style));
      },
    ),
  ],
);
