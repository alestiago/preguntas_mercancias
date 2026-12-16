import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appContinueWithEmailButtonComponent = WidgetbookComponent(
  name: 'AppContinueWithEmailButton',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Continuar con correo electrónico',
        );
        return UseCaseFrame(
          builder: (context) => SizedBox(
            width: 360,
            child: AppContinueWithEmailButton(
              onPressed: enabled
                  ? () =>
                        showCallbackNotification(context, 'onPressed', 'Email')
                  : null,
              child: Text(label),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final size = context.knobs.double.slider(
          label: 'Style: icon size',
          min: 14,
          max: 28,
          initialValue: 16,
        );
        final height = context.knobs.double.slider(
          label: 'Style: minimum height',
          min: 44,
          max: 64,
          initialValue: 44,
        );
        return UseCaseFrame(
          builder: (context) => SizedBox(
            width: 360,
            child: AppContinueWithEmailButton(
              style: AppContinueWithEmailButtonStyle(
                buttonStyle: AppButtonStyle(height: height, iconSize: size),
              ),
              onPressed: () =>
                  showCallbackNotification(context, 'onPressed', 'Email'),
              child: const Text('Continuar con correo electrónico'),
            ),
          ),
        );
      },
    ),
  ],
);
