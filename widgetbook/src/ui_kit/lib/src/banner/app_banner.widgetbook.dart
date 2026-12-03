import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appBannerComponent = WidgetbookComponent(
  name: 'AppBanner',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final message = context.knobs.string(
          label: 'Message',
          initialValue: 'Las preguntas nuevas se descargan en segundo plano.',
        );
        final showAction = context.knobs.boolean(
          label: 'Show action',
          initialValue: false,
        );

        return UseCaseFrame(
          builder: (context) => AppBanner(
            icon: const Icon(Icons.info_outline),
            action: showAction
                ? TextButton(
                    onPressed: () =>
                        showCallbackNotification(context, 'action'),
                    child: const Text('Ver'),
                  )
                : null,
            child: Text(message),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Results',
      builder: (_) => UseCaseFrame(
        builder: (context) {
          final colors = UiKitTheme.of(context).colors;

          return Column(
            children: [
              AppBanner(
                icon: const Icon(Icons.check_circle),
                style: AppBannerStyle(
                  backgroundColor: colors.correctContainer,
                  textStyle: TextStyle(color: colors.onCorrectContainer),
                  iconColor: colors.correct,
                ),
                child: const Text('Correcto'),
              ),
              const SizedBox(height: 12),
              AppBanner(
                icon: const Icon(Icons.cancel),
                style: AppBannerStyle(
                  backgroundColor: colors.incorrectContainer,
                  textStyle: TextStyle(color: colors.onIncorrectContainer),
                  iconColor: colors.incorrect,
                ),
                child: const Text('Incorrecto · Era la C'),
              ),
            ],
          );
        },
      ),
    ),
    WidgetbookUseCase(
      name: 'Failure with action',
      builder: (_) => UseCaseFrame(
        builder: (context) {
          final colors = UiKitTheme.of(context).colors;

          return AppBanner(
            icon: const Icon(Icons.error_outline),
            style: AppBannerStyle(
              backgroundColor: colors.incorrectContainer,
              textStyle: TextStyle(color: colors.onIncorrectContainer),
              iconColor: colors.onIncorrectContainer,
            ),
            action: TextButton(
              onPressed: () => showCallbackNotification(context, 'retry'),
              child: const Text('Reintentar'),
            ),
            child: const Text(
              'No se pudieron cargar las preguntas. Comprueba el espacio '
              'disponible y vuelve a intentarlo.',
            ),
          );
        },
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppBannerStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: Colors.indigo.shade50,
          ),
          side: BorderSide(
            color: context.knobs.color(
              label: 'Style: border color',
              initialValue: Colors.indigo,
            ),
          ),
          textStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: text color',
              initialValue: Colors.indigo.shade900,
            ),
          ),
          iconColor: context.knobs.color(
            label: 'Style: icon color',
            initialValue: Colors.indigo,
          ),
          iconSize: context.knobs.double.slider(
            label: 'Style: icon size',
            initialValue: 22,
            min: 16,
            max: 40,
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppBanner(
            style: style,
            icon: const Icon(Icons.star),
            child: const Text('Racha de 10 respuestas correctas'),
          ),
        );
      },
    ),
  ],
);
