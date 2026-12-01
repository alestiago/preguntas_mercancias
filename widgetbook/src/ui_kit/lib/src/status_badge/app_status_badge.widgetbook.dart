import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appStatusBadgeComponent = WidgetbookComponent(
  name: 'AppStatusBadge',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (_) => UseCaseFrame(
        builder: (_) => const AppStatusBadge(
          semanticLabel: 'Sin responder',
          child: Icon(Icons.horizontal_rule),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppStatusBadgeStyle(
          color: context.knobs.color(
            label: 'Style: color',
            initialValue: Colors.green,
          ),
          radius: context.knobs.double.slider(
            label: 'Style: radius',
            initialValue: 20,
            min: 12,
            max: 48,
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppStatusBadge(
            semanticLabel: 'Correcta',
            style: style,
            child: const Icon(Icons.check),
          ),
        );
      },
    ),
  ],
);
