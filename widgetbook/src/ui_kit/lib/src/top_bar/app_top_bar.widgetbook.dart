import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appTopBarComponent = WidgetbookComponent(
  name: 'AppTopBar',
  useCases: [
    WidgetbookUseCase(
      name: 'Home',
      builder: (context) => UseCaseFrame(
        padding: EdgeInsets.zero,
        builder: (_) => AppTopBar(
          title: const Text('Preguntas SCS Enfermería'),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
            IconButton(onPressed: () {}, icon: const Icon(Icons.history)),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'With progress',
      builder: (context) => UseCaseFrame(
        padding: EdgeInsets.zero,
        builder: (_) => AppTopBar(
          leading: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Text('Pendientes'),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: Text('12 de 40'),
            ),
          ],
          bottomHeight: 3,
          bottom: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: AppProgressBar(
              segments: [AppProgressSegment(value: 12, color: Colors.teal)],
              total: 40,
              style: AppProgressBarStyle(height: 3),
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppTopBarStyle(
          backgroundColor: context.knobs.color(
            label: 'Style: background color',
            initialValue: const Color(0xFFF7F6F2),
          ),
          titleTextStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: title color',
              initialValue: Colors.indigo,
            ),
          ),
        );

        return UseCaseFrame(
          padding: EdgeInsets.zero,
          builder: (_) => AppTopBar(style: style, title: const Text('Ajustes')),
        );
      },
    ),
  ],
);
