import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appEmptySlotComponent = WidgetbookComponent(
  name: 'AppEmptySlot',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => UseCaseFrame(
        builder: (context) => ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            spacing: 16,
            children: [
              const AppEmptySlot(
                icon: Icon(Icons.add),
                title: Text('Hueco libre'),
                subtitle: Text('Entra con tu cuenta en otro dispositivo.'),
              ),
              AppEmptySlot(
                icon: const Icon(Icons.add),
                title: const Text('Nueva plantilla'),
                subtitle: const Text('Guarda tu propio simulacro.'),
                onTap: () => showCallbackNotification(context, 'onTap'),
              ),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final dash = context.knobs.double.slider(
          label: 'Style: dash',
          initialValue: 6,
          min: 1,
          max: 16,
        );
        final gap = context.knobs.double.slider(
          label: 'Style: gap',
          initialValue: 4,
          min: 1,
          max: 12,
        );
        final color = context.knobs.color(
          label: 'Style: border',
          initialValue: Colors.indigo,
        );
        return UseCaseFrame(
          builder: (context) => AppEmptySlot(
            style: AppEmptySlotStyle(dash: dash, gap: gap, borderColor: color),
            icon: const Icon(Icons.add),
            title: const Text('Hueco libre'),
            onTap: () => showCallbackNotification(context, 'onTap'),
          ),
        );
      },
    ),
  ],
);
