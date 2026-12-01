import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appPillComponent = WidgetbookComponent(
  name: 'AppPill',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final text = context.knobs.string(
          label: 'Text',
          initialValue: '12/30 (40%)',
        );

        return UseCaseFrame(builder: (_) => AppPill(child: Text(text)));
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppPillStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: Colors.indigo,
          ),
          textStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: text color',
              initialValue: Colors.white,
            ),
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppPill(style: style, child: const Text('3')),
        );
      },
    ),
  ],
);
