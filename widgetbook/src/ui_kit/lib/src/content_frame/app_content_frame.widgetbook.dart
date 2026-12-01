import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appContentFrameComponent = WidgetbookComponent(
  name: 'AppContentFrame',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final style = AppContentFrameStyle(
          maxWidth: context.knobs.double.slider(
            label: 'Style: max width',
            initialValue: AppLayout.maxContentWidth,
            min: 200,
            max: 1200,
          ),
          padding: EdgeInsets.all(
            context.knobs.double.slider(
              label: 'Style: padding',
              initialValue: 20,
              min: 0,
              max: 64,
            ),
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppContentFrame(
            heightFactor: 1,
            style: style,
            child: const SizedBox(
              width: double.infinity,
              child: AppSurface(child: Text('Contenido centrado')),
            ),
          ),
        );
      },
    ),
  ],
);
