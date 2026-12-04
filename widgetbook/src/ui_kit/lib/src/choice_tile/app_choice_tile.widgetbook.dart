import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appChoiceTileComponent = WidgetbookComponent(
  name: 'AppChoiceTile',
  useCases: [
    WidgetbookUseCase(
      name: 'Answers',
      builder: (context) => UseCaseFrame(
        builder: (_) => Column(
          spacing: 10,
          children: [
            AppChoiceTile(
              marker: const Text('A'),
              state: AppChoiceState.incorrect,
              trailing: const Icon(Icons.close),
              child: const Text(
                'Valora la fuerza muscular, reflejos y movilización.',
              ),
            ),
            AppChoiceTile(
              marker: const Text('B'),
              state: AppChoiceState.correct,
              trailing: const Icon(Icons.check),
              child: const Text(
                'Valora la apertura de ojos, la respuesta motora y la '
                'respuesta verbal.',
              ),
            ),
            AppChoiceTile(
              marker: const Text('C'),
              onTap: () {},
              child: const Text('Su puntuación oscila de 0-10 puntos.'),
            ),
            AppChoiceTile(
              marker: const Text('D'),
              state: AppChoiceState.selected,
              onTap: () {},
              child: const Text('Es muy útil en la valoración del trauma.'),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Radio',
      builder: (context) {
        final selected = context.knobs.boolean(
          label: 'Selected',
          initialValue: true,
        );
        return UseCaseFrame(
          builder: (_) => AppChoiceTile(
            state: selected ? AppChoiceState.selected : AppChoiceState.idle,
            onTap: () {},
            trailing: const Icon(Icons.lock_outline),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Examen oficial'),
                Text('30 preguntas · corrección al final'),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppChoiceTileStyle(
          correctColor: context.knobs.color(
            label: 'Style: correct color',
            initialValue: Colors.green,
          ),
          correctBackgroundColor: context.knobs.color(
            label: 'Style: correct background',
            initialValue: Colors.green.shade50,
          ),
          borderRadius: BorderRadius.circular(20),
        );

        return UseCaseFrame(
          builder: (_) => AppChoiceTile(
            style: style,
            marker: const Text('A'),
            state: AppChoiceState.correct,
            trailing: const Icon(Icons.check),
            child: const Text('Un pacto por el que el dueño cede el uso.'),
          ),
        );
      },
    ),
  ],
);
