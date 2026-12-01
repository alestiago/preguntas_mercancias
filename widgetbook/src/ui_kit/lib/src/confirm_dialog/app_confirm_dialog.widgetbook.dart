import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appConfirmDialogComponent = WidgetbookComponent(
  name: 'AppConfirmDialog',
  useCases: [
    WidgetbookUseCase(
      name: 'Inline',
      builder: (_) => UseCaseFrame(
        builder: (context) => AppConfirmDialog(
          title: const Text('¿Borrar el progreso?'),
          content: const Text('Esta acción no se puede deshacer.'),
          cancelLabel: const Text('Cancelar'),
          confirmLabel: const Text('Borrar'),
          onCancel: () => showCallbackNotification(context, 'onCancel'),
          onConfirm: () => showCallbackNotification(context, 'onConfirm'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppConfirmDialogStyle(
          titleTextStyle: TextStyle(
            fontSize: 22,
            color: context.knobs.color(
              label: 'Style: title color',
              initialValue: Colors.red,
            ),
          ),
          confirmButtonStyle: FilledButton.styleFrom(
            backgroundColor: context.knobs.color(
              label: 'Style: confirm color',
              initialValue: Colors.red,
            ),
          ),
        );

        return UseCaseFrame(
          builder: (context) => AppConfirmDialog(
            style: style,
            title: const Text('¿Borrar el progreso?'),
            content: const Text('Esta acción no se puede deshacer.'),
            cancelLabel: const Text('Cancelar'),
            confirmLabel: const Text('Borrar'),
            onCancel: () => showCallbackNotification(context, 'onCancel'),
            onConfirm: () => showCallbackNotification(context, 'onConfirm'),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Shown over a page',
      builder: (_) => UseCaseFrame(
        builder: (context) => FilledButton(
          onPressed: () async {
            final confirmed = await AppConfirmDialog.show(
              context,
              title: const Text('¿Borrar el progreso?'),
              content: const Text('Esta acción no se puede deshacer.'),
              cancelLabel: const Text('Cancelar'),
              confirmLabel: const Text('Borrar'),
            );
            if (context.mounted) {
              showCallbackNotification(context, 'show', confirmed);
            }
          },
          child: const Text('Abrir'),
        ),
      ),
    ),
  ],
);
