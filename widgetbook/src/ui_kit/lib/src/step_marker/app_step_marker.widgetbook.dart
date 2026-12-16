import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appStepMarkerComponent = WidgetbookComponent(
  name: 'AppStepMarker',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => UseCaseFrame(
        builder: (_) => Wrap(
          spacing: 16,
          children: [
            for (final state in AppStepState.values)
              AppStepMarker(
                state: state,
                semanticLabel: state.name,
                child: const Text('2'),
              ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final state = context.knobs.object.segmented(
          label: 'State',
          options: AppStepState.values,
          initialOption: AppStepState.current,
          labelBuilder: (state) => state.name,
        );
        final size = context.knobs.double.slider(
          label: 'Style: size',
          initialValue: 32,
          min: 24,
          max: 56,
        );
        final color = context.knobs.color(
          label: 'Style: color',
          initialValue: Colors.indigo,
        );
        return UseCaseFrame(
          builder: (_) => AppStepMarker(
            state: state,
            style: AppStepMarkerStyle(
              size: size,
              currentBorderColor: color,
              currentColor: color,
              upcomingColor: color,
              upcomingBorderColor: color,
              doneColor: color,
            ),
            child: const Text('1'),
          ),
        );
      },
    ),
  ],
);
