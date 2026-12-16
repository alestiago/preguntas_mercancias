import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appButtonComponent = WidgetbookComponent(
  name: 'AppButton',
  useCases: [
    WidgetbookUseCase(
      name: 'Kinds',
      builder: (context) {
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );
        final onPressed = enabled ? () {} : null;

        return UseCaseFrame(
          builder: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AppButton(
                onPressed: onPressed,
                trailing: const Icon(Icons.arrow_forward),
                child: const Text('Continuar practicando'),
              ),
              AppButton(
                kind: AppButtonKind.secondary,
                onPressed: onPressed,
                child: const Text('Volver al inicio'),
              ),
              AppButton(
                kind: AppButtonKind.quiet,
                onPressed: onPressed,
                leading: const Icon(Icons.add),
                child: const Text('Nueva plantilla'),
              ),
              AppButton(
                kind: AppButtonKind.danger,
                onPressed: onPressed,
                child: const Text('Descartar intento'),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Side by side',
      builder: (context) => UseCaseFrame(
        builder: (_) => Row(
          children: [
            Expanded(
              child: AppButton(
                kind: AppButtonKind.secondary,
                onPressed: () {},
                child: const Text('Anterior'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AppButton(
                onPressed: () {},
                trailing: const Icon(Icons.arrow_forward),
                child: const Text('Siguiente'),
              ),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Compact and destructive',
      builder: (context) {
        final enabled = context.knobs.boolean(
          label: 'Enabled',
          initialValue: true,
        );
        return UseCaseFrame(
          builder: (context) {
            final compact = AppButtonStyle.compact(context);
            return ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      for (final label in ['Google', 'Correo'])
                        Expanded(
                          child: AppButton(
                            kind: AppButtonKind.secondary,
                            style: compact,
                            onPressed: enabled
                                ? () => showCallbackNotification(
                                    context,
                                    'onPressed',
                                    label,
                                  )
                                : null,
                            child: Text(label),
                          ),
                        ),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AppButton(
                      kind: AppButtonKind.secondary,
                      style: compact.merge(AppButtonStyle.destructive(context)),
                      onPressed: enabled
                          ? () => showCallbackNotification(
                              context,
                              'onPressed',
                              'Cerrar sesión',
                            )
                          : null,
                      child: const Text('Cerrar sesión'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppButtonStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: Colors.indigo,
          ),
          foregroundColor: context.knobs.color(
            label: 'Style: foreground color',
            initialValue: Colors.white,
          ),
          borderRadius: BorderRadius.circular(
            context.knobs.double.slider(
              label: 'Style: radius',
              initialValue: 24,
              max: 30,
            ),
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppButton(
            onPressed: () {},
            style: style,
            child: const Text('Empezar'),
          ),
        );
      },
    ),
  ],
);
