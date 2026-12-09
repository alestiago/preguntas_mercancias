import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appFieldButtonComponent = WidgetbookComponent(
  name: 'AppFieldButton',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Acierto',
        );
        final value = context.knobs.string(label: 'Value', initialValue: '+1');
        return UseCaseFrame(
          builder: (context) => SizedBox(
            width: 120,
            child: AppFieldButton(
              label: Text(label),
              value: Text(value),
              onTap: () => showCallbackNotification(context, 'onTap'),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Colored values',
      builder: (context) {
        return UseCaseFrame(
          builder: (context) {
            final colors = UiKitTheme.of(context).colors;
            Widget field(String label, String value, Color? color) {
              return Expanded(
                child: AppFieldButton(
                  label: Text(label),
                  value: Text(value, style: TextStyle(color: color)),
                  onTap: () => showCallbackNotification(context, 'onTap'),
                ),
              );
            }

            return Row(
              children: [
                field('Acierto', '+1', colors.onCorrectContainer),
                const SizedBox(width: AppSpacing.space8),
                field('Fallo', '−0,25', colors.onIncorrectContainer),
                const SizedBox(width: AppSpacing.space8),
                field('En blanco', '0', null),
              ],
            );
          },
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppFieldButtonStyle(
          borderColor: context.knobs.color(
            label: 'Style: border color',
            initialValue: Colors.indigo,
          ),
          valueTextStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: value color',
              initialValue: Colors.indigo,
            ),
          ),
          height: context.knobs.double.slider(
            label: 'Style: height',
            initialValue: 48,
            min: 40,
            max: 72,
          ),
        );
        return UseCaseFrame(
          builder: (_) => SizedBox(
            width: 120,
            child: AppFieldButton(
              style: style,
              label: const Text('Acierto'),
              value: const Text('+1'),
              onTap: () {},
            ),
          ),
        );
      },
    ),
  ],
);
