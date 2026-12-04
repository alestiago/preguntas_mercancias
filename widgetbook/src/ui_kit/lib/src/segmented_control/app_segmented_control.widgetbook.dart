import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appSegmentedControlComponent = WidgetbookComponent(
  name: 'AppSegmentedControl',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final selected = context.knobs.int.slider(
          label: 'Selected',
          initialValue: 0,
          max: 1,
        );
        return UseCaseFrame(
          builder: (_) => AppSegmentedControl(
            segments: const [Text('Simulacros'), Text('Respuestas')],
            selectedIndex: selected,
            onChanged: (_) {},
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppSegmentedControlStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: Colors.indigo.shade50,
          ),
          selectedTextStyle: const TextStyle(color: Colors.indigo),
        );
        return UseCaseFrame(
          builder: (_) => AppSegmentedControl(
            style: style,
            segments: const [Text('Todas'), Text('Falladas'), Text('Hoy')],
            selectedIndex: 1,
            onChanged: (_) {},
          ),
        );
      },
    ),
  ],
);
