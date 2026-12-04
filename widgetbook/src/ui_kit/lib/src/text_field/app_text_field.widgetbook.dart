import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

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
      name: 'Plain',
      builder: (context) => UseCaseFrame(
        builder: (_) => AppTextField(
          controller: TextEditingController(text: 'Repaso rápido'),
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
