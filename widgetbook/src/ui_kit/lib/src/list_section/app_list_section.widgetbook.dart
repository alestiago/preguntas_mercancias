import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appListSectionComponent = WidgetbookComponent(
  name: 'AppListSection',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        return UseCaseFrame(
          builder: (_) => AppListSection(
            label: const Text('Más formas de estudiar'),
            dividerIndent: 52,
            children: [
              AppListRow(
                leading: AppStatusBadge(
                  style: AppStatusBadgeStyle(color: colors.review),
                  child: const Icon(Icons.replay),
                ),
                title: const Text('Repasar fallos'),
                subtitle: const Text('Vuelven hasta que las aciertes'),
                trailing: const Text('31'),
                onTap: () {},
              ),
              AppListRow(
                leading: AppStatusBadge(
                  style: AppStatusBadgeStyle(color: colors.accent),
                  child: const Icon(Icons.timer_outlined),
                ),
                title: const Text('Simulacro'),
                subtitle: const Text('30 preguntas, como en el examen'),
                onTap: () {},
              ),
              AppListRow(
                leading: const AppStatusBadge(child: Icon(Icons.insights)),
                title: const Text('Historial'),
                subtitle: const Text('Tus simulacros y respuestas'),
                onTap: () {},
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppListSectionStyle(
          dividerColor: context.knobs.color(
            label: 'Style: divider color',
            initialValue: Colors.indigo,
          ),
          labelTextStyle: const TextStyle(fontWeight: FontWeight.w600),
        );

        return UseCaseFrame(
          builder: (_) => AppListSection(
            style: style,
            label: const Text('Información'),
            children: [
              AppListRow(
                title: const Text('Fuente de las preguntas'),
                onTap: () {},
              ),
              const AppListRow(
                title: Text('Versión'),
                trailing: Text('1.0.0 (1)'),
              ),
            ],
          ),
        );
      },
    ),
  ],
);
