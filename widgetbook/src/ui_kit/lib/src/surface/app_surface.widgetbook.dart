import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appSurfaceComponent = WidgetbookComponent(
  name: 'AppSurface',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (_) => UseCaseFrame(
        builder: (_) => const AppSurface(child: Text('Contenido agrupado')),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppSurfaceStyle(
          color: context.knobs.color(
            label: 'Style: color',
            initialValue: Colors.amber.shade100,
          ),
          side:
              context.knobs.boolean(label: 'Style: outline', initialValue: true)
              ? const BorderSide(color: Colors.amber)
              : BorderSide.none,
          padding: EdgeInsets.all(
            context.knobs.double.slider(
              label: 'Style: padding',
              initialValue: 24,
              min: 0,
              max: 48,
            ),
          ),
        );

        return UseCaseFrame(
          builder: (_) =>
              AppSurface(style: style, child: const Text('Contenido agrupado')),
        );
      },
    ),
  ],
);
