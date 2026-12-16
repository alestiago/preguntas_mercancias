import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appContinueWithGoogleButtonComponent = WidgetbookComponent(
  name: 'AppContinueWithGoogleButton',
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
          initialValue: 'Continuar con Google',
        );
        return UseCaseFrame(
          builder: (context) => SizedBox(
            width: 360,
            child: AppContinueWithGoogleButton(
              onPressed: enabled
                  ? () =>
                        showCallbackNotification(context, 'onPressed', 'Google')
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
          initialValue: 18,
        );
        final height = context.knobs.double.slider(
          label: 'Style: minimum height',
          min: 44,
          max: 64,
          initialValue: 50,
        );
        return UseCaseFrame(
          builder: (context) => SizedBox(
            width: 360,
            child: AppContinueWithGoogleButton(
              style: AppContinueWithGoogleButtonStyle(
                buttonStyle: AppButtonStyle(height: height, iconSize: size),
              ),
              onPressed: () =>
                  showCallbackNotification(context, 'onPressed', 'Google'),
              child: const Text('Continuar con Google'),
            ),
          ),
        );
      },
    ),
  ],
);
