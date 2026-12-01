import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appMessagePanelComponent = WidgetbookComponent(
  name: 'AppMessagePanel',
  useCases: [
    WidgetbookUseCase(
      name: 'Interactive',
      builder: (context) {
        final message = context.knobs.string(
          label: 'Message',
          initialValue: 'No se pudieron cargar las preguntas.',
        );
        final showAction = context.knobs.boolean(
          label: 'Show action',
          initialValue: true,
        );
        final iconColor = context.knobs.color(
          label: 'Style: icon color',
          initialValue: Colors.orange,
        );
        final iconSize = context.knobs.double.slider(
          label: 'Style: icon size',
          initialValue: 42,
          min: 16,
          max: 96,
        );

        return UseCaseFrame(
          builder: (context) => AppMessagePanel(
            style: AppMessagePanelStyle(
              iconColor: iconColor,
              iconSize: iconSize,
            ),
            icon: const Icon(Icons.warning_amber),
            message: Text(message),
            action: showAction
                ? FilledButton(
                    onPressed: () =>
                        showCallbackNotification(context, 'action'),
                    child: const Text('Reintentar'),
                  )
                : null,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Long message',
      builder: (_) => UseCaseFrame(
        builder: (_) => const AppMessagePanel(
          icon: Icon(Icons.cloud_off),
          message: Text(
            'No se pudo completar la operación. Comprueba la conexión y vuelve '
            'a intentarlo cuando estés preparado.',
          ),
        ),
      ),
    ),
  ],
);
