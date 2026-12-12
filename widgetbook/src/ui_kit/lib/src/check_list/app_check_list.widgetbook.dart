import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appCheckListComponent = WidgetbookComponent(
  name: 'AppCheckList',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final showsSubtitle = context.knobs.boolean(
          label: 'Show subtitle',
          initialValue: true,
        );
        return UseCaseFrame(
          builder: (_) => AppCheckList(
            items: [
              AppCheckListItem(
                title: const Text('Simulacros ilimitados'),
                subtitle: showsSubtitle
                    ? const Text('Te quedan 2 de 3 gratis')
                    : null,
              ),
              const AppCheckListItem(
                title: Text('Tus propias plantillas de simulacro'),
              ),
              const AppCheckListItem(
                title: Text('Todos los resultados al buscar preguntas'),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'With own icons',
      builder: (context) {
        return UseCaseFrame(
          builder: (context) => AppCheckList(
            items: [
              const AppCheckListItem(title: Text('Todas las preguntas')),
              const AppCheckListItem(
                title: Text('Práctica y repaso de fallos'),
              ),
              AppCheckListItem(
                title: const Text('Simulacros ilimitados'),
                icon: Icon(
                  Icons.remove,
                  semanticLabel: 'No incluido',
                  color: UiKitTheme.of(context).colors.outlineStrong,
                ),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppCheckListStyle(
          iconColor: context.knobs.color(
            label: 'Style: icon color',
            initialValue: Colors.indigo,
          ),
          iconSize: context.knobs.double.slider(
            label: 'Style: icon size',
            initialValue: 24,
            min: 12,
            max: 32,
          ),
          titleTextStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: title color',
              initialValue: Colors.indigo.shade900,
            ),
          ),
        );
        return UseCaseFrame(
          builder: (_) => AppCheckList(
            style: style,
            items: const [
              AppCheckListItem(title: Text('Simulacros ilimitados')),
              AppCheckListItem(
                title: Text('Tus propias plantillas de simulacro'),
                subtitle: Text('Elige preguntas, tiempo y puntuación'),
              ),
            ],
          ),
        );
      },
    ),
  ],
);
