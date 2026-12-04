import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appNumberStepperComponent = WidgetbookComponent(
  name: 'AppNumberStepper',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final value = context.knobs.int.slider(
          label: 'Value',
          initialValue: 10,
          min: 1,
          max: 540,
        );
        return UseCaseFrame(
          builder: (_) => AppNumberStepper(
            value: value,
            min: 1,
            max: 540,
            onChanged: (_) {},
            decrementIcon: const Icon(Icons.remove, semanticLabel: 'Menos'),
            incrementIcon: const Icon(Icons.add, semanticLabel: 'Más'),
            semanticLabel: 'Número de preguntas',
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppNumberStepperStyle(
          borderColor: context.knobs.color(
            label: 'Style: border color',
            initialValue: Colors.indigo,
          ),
          iconColor: Colors.indigo,
        );
        return UseCaseFrame(
          builder: (_) => AppNumberStepper(
            style: style,
            value: 30,
            min: 1,
            max: 120,
            onChanged: (_) {},
            decrementIcon: const Icon(Icons.remove),
            incrementIcon: const Icon(Icons.add),
          ),
        );
      },
    ),
  ],
);
