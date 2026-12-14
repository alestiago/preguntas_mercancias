import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appSheetComponent = WidgetbookComponent(
  name: 'AppSheet',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => UseCaseFrame(
        scrollable: false,
        padding: EdgeInsets.zero,
        builder: (_) => const Align(
          alignment: Alignment.bottomCenter,
          child: AppSheet(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text('Preguntas'), SizedBox(height: 120)],
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Shown',
      builder: (context) => UseCaseFrame(
        builder: (context) => AppButton(
          onPressed: () => AppSheet.show<void>(
            context,
            builder: (_) => const Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Text('Preguntas'),
            ),
          ),
          child: const Text('Abrir la hoja'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppSheetStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: const Color(0xFFF7F6F2),
          ),
          side: BorderSide(
            color: context.knobs.color(
              label: 'Style: outline color',
              initialValue: const Color(0xFFE6E4DF),
            ),
          ),
          radius: const Radius.circular(28),
        );
        return UseCaseFrame(
          scrollable: false,
          padding: EdgeInsets.zero,
          builder: (_) => Align(
            alignment: Alignment.bottomCenter,
            child: AppSheet(
              style: style,
              child: const SizedBox(height: 120, child: Text('Contenido')),
            ),
          ),
        );
      },
    ),
  ],
);
