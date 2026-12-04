import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appListRowComponent = WidgetbookComponent(
  name: 'AppListRow',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        final subtitle = context.knobs.boolean(
          label: 'Subtitle',
          initialValue: true,
        );

        return UseCaseFrame(
          builder: (_) => AppListRow(
            leading: AppStatusBadge(
              style: AppStatusBadgeStyle(color: colors.review),
              child: const Icon(Icons.replay),
            ),
            title: const Text('Repasar fallos'),
            subtitle: subtitle
                ? const Text('Vuelven hasta que las aciertes')
                : null,
            trailing: const Text('31'),
            onTap: () {},
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'With a switch',
      builder: (context) {
        final value = context.knobs.boolean(label: 'On', initialValue: true);
        return UseCaseFrame(
          builder: (_) => AppListRow(
            title: const Text('Mezclar las respuestas'),
            subtitle: const Text(
              'Cambia el orden de las opciones para que no las memorices.',
            ),
            trailing: AppSwitch(value: value, onChanged: (_) {}),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppListRowStyle(
          titleTextStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: title color',
              initialValue: const Color(0xFFB3473A),
            ),
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppListRow(
            style: style,
            title: const Text('Reiniciar progreso'),
            subtitle: const Text('Borra tus respuestas y simulacros.'),
            onTap: () {},
            showsChevron: false,
          ),
        );
      },
    ),
  ],
);
