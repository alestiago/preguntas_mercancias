import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appStatComponent = WidgetbookComponent(
  name: 'AppStat',
  useCases: [
    WidgetbookUseCase(
      name: 'Legend',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        return UseCaseFrame(
          builder: (_) => Row(
            children: [
              Expanded(
                child: AppStat(
                  markerColor: colors.correct,
                  label: const Text('Dominadas'),
                  value: const Text('248'),
                ),
              ),
              Expanded(
                child: AppStat(
                  markerColor: colors.review,
                  label: const Text('Por repasar'),
                  value: const Text('31'),
                ),
              ),
              Expanded(
                child: AppStat(
                  markerColor: colors.outlineStrong,
                  label: const Text('Pendientes'),
                  value: const Text('261'),
                ),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Card',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        return UseCaseFrame(
          builder: (context) => Row(
            children: [
              Expanded(
                child: AppStat(
                  style: AppStatStyle.card(context),
                  markerColor: colors.correct,
                  label: const Text('Correctas'),
                  value: const Text('34'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppStat(
                  style: AppStatStyle.card(context),
                  markerColor: colors.review,
                  label: const Text('Por repasar'),
                  value: const Text('6'),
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
        final style = AppStatStyle(
          valueTextStyle: TextStyle(
            fontSize: 32,
            color: context.knobs.color(
              label: 'Style: value color',
              initialValue: Colors.indigo,
            ),
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppStat(
            style: style,
            markerColor: Colors.indigo,
            label: const Text('Simulacros'),
            value: const Text('12'),
          ),
        );
      },
    ),
  ],
);
