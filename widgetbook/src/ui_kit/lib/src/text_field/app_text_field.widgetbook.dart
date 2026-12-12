import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appTextFieldComponent = WidgetbookComponent(
  name: 'AppTextField',
  useCases: [
    WidgetbookUseCase(
      name: 'Search',
      builder: (context) => UseCaseFrame(
        builder: (_) => AppTextField(
          hint: const Text('Palabras, norma o código'),
          leading: const Icon(Icons.search),
          trailing: IconButton(onPressed: () {}, icon: const Icon(Icons.close)),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Still',
      builder: (context) {
        final text = context.knobs.string(label: 'Text', initialValue: '');
        final focused = context.knobs.boolean(
          label: 'Focused',
          initialValue: false,
        );
        return UseCaseFrame(
          builder: (_) => AppTextField.still(
            text: text,
            focused: focused,
            hint: const Text('Buscar preguntas'),
            leading: const Icon(Icons.search),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Plain',
      builder: (context) => UseCaseFrame(
        builder: (_) => AppTextField(
          controller: TextEditingController(text: 'Repaso rápido'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Labeled',
      builder: (context) {
        final label = context.knobs.string(
          label: 'Label',
          initialValue: 'Número de preguntas',
        );
        final error = context.knobs.stringOrNull(
          label: 'Error',
          initialValue: null,
        );
        return UseCaseFrame(
          builder: (_) => AppTextField(
            label: Text(label),
            error: error == null ? null : Text(error),
            controller: TextEditingController(text: '30'),
            keyboardType: TextInputType.number,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Next to a field button',
      builder: (context) => UseCaseFrame(
        builder: (context) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.space8,
          children: [
            const Expanded(flex: 2, child: AppTextField(label: Text('Nombre'))),
            Expanded(
              child: AppFieldButton(
                label: const Text('Acierto'),
                value: const Text('+1'),
                onTap: () => showCallbackNotification(context, 'onTap'),
              ),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppTextFieldStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: const Color(0xFFF7F6F2),
          ),
          focusedBorderColor: context.knobs.color(
            label: 'Style: focused border color',
            initialValue: Colors.indigo,
          ),
        );
        return UseCaseFrame(
          builder: (_) =>
              AppTextField(style: style, hint: const Text('Nombre')),
        );
      },
    ),
  ],
);
