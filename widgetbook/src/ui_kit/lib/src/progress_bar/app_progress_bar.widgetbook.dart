import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appProgressBarComponent = WidgetbookComponent(
  name: 'AppProgressBar',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        final correct = context.knobs.int.slider(
          label: 'Correct',
          initialValue: 248,
          max: 540,
        );
        final review = context.knobs.int.slider(
          label: 'To review',
          initialValue: 31,
          max: 540,
        );

        return UseCaseFrame(
          builder: (_) => AppProgressBar(
            total: 540,
            segments: [
              AppProgressSegment(value: correct, color: colors.correct),
              AppProgressSegment(value: review, color: colors.review),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'One of thousands',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        return UseCaseFrame(
          builder: (_) => AppProgressBar(
            total: 4475,
            segments: [
              AppProgressSegment(value: 1, color: colors.correct),
              AppProgressSegment(value: 1, color: colors.review),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final colors = UiKitTheme.of(context).colors;
        final style = AppProgressBarStyle(
          height: context.knobs.double.slider(
            label: 'Style: height',
            initialValue: 16,
            min: 2,
            max: 24,
          ),
          trackColor: context.knobs.color(
            label: 'Style: track color',
            initialValue: Colors.indigo.shade50,
          ),
        );

        return UseCaseFrame(
          builder: (_) => AppProgressBar(
            style: style,
            total: 10,
            segments: [AppProgressSegment(value: 4, color: colors.accent)],
          ),
        );
      },
    ),
  ],
);
