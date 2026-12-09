import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appNumberStepperComponent = WidgetbookComponent(
  name: 'AppNumberStepper',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final value = context.knobs.int.slider(
          label: 'Value',
          initialValue: 10,
          min: 1,
          max: 540,
        );
        return UseCaseFrame(
          builder: (context) => AppNumberStepper(
            value: AppNumberStepperValue(
              value: value.toDouble(),
              range: const ClosedRange(1, 540),
            ),
            onChanged: (value) =>
                showCallbackNotification(context, 'onChanged', value),
            decrementIcon: const Icon(Icons.remove, semanticLabel: 'Menos'),
            incrementIcon: const Icon(Icons.add, semanticLabel: 'Más'),
            semanticLabel: 'Número de preguntas',
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Decimal step',
      builder: (context) {
        final value = context.knobs.double.slider(
          label: 'Value',
          initialValue: -0.25,
          min: -3,
          max: 0,
          divisions: 12,
        );
        final step = context.knobs.double.slider(
          label: 'Step',
          initialValue: 0.25,
          min: 0.25,
          max: 1,
          divisions: 3,
        );
        return UseCaseFrame(
          builder: (context) => SizedBox(
            width: 180,
            child: AppNumberStepper(
              value: AppNumberStepperValue(
                value: value,
                range: const ClosedRange(-3, 0),
                step: step,
              ),
              onChanged: (value) =>
                  showCallbackNotification(context, 'onChanged', value),
              valueLabel: Text(_signedWithDecimalComma(value)),
              decrementIcon: const Icon(Icons.remove, semanticLabel: 'Menos'),
              incrementIcon: const Icon(Icons.add, semanticLabel: 'Más'),
              semanticLabel: 'Puntos por fallo',
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppNumberStepperStyle(
          borderColor: context.knobs.color(
            label: 'Style: border color',
            initialValue: Colors.indigo,
          ),
          iconColor: Colors.indigo,
        );
        return UseCaseFrame(
          builder: (_) => AppNumberStepper(
            style: style,
            value: AppNumberStepperValue(
              value: 30,
              range: const ClosedRange(1, 120),
            ),
            onChanged: (_) {},
            decrementIcon: const Icon(Icons.remove),
            incrementIcon: const Icon(Icons.add),
          ),
        );
      },
    ),
  ],
);

/// "+1", "−0,25" or "0": how a caller may format the value for the reader.
String _signedWithDecimalComma(double value) {
  if (value == 0) return '0';
  final digits = value
      .abs()
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'\.?0+$'), '')
      .replaceAll('.', ',');
  return '${value > 0 ? '+' : '−'}$digits';
}
