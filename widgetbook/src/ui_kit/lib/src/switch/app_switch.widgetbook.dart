import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appSwitchComponent = WidgetbookComponent(
  name: 'AppSwitch',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final value = context.knobs.boolean(label: 'On', initialValue: true);
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );
        return UseCaseFrame(
          builder: (_) =>
              AppSwitch(value: value, onChanged: enabled ? (_) {} : null),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppSwitchStyle(
          activeTrackColor: context.knobs.color(
            label: 'Style: active track color',
            initialValue: Colors.indigo,
          ),
        );
        return UseCaseFrame(
          builder: (_) =>
              AppSwitch(value: true, onChanged: (_) {}, style: style),
        );
      },
    ),
  ],
);
