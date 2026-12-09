import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';

/// The page with sample text. Each app's own tips are under its folder
/// (`pm_app/lib/src`, `scs_preguntas/lib/src`).
final studyTipViewComponent = WidgetbookComponent(
  name: 'StudyTipView',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final kind = context.knobs.object.segmented(
          label: 'Kind',
          options: StudyTipKind.values,
          initialOption: StudyTipKind.trick,
          labelBuilder: (kind) => kind.name,
        );
        return StudyTipView(
          tip: StudyTip(
            id: 'sample',
            kind: kind,
            title: '«Todas son correctas» suele ser la buena',
            body:
                'Cuando aparece entre las opciones, es la respuesta correcta '
                '**casi 2 de cada 3 veces**. Si dudas entre ella y otra, '
                'apuesta por ella.',
            evidence:
                'Correcta en el 64 % de las 401 preguntas oficiales que la '
                'tienen.',
            illustration: const Placeholder(),
          ),
          onDismissed: () => showCallbackNotification(context, 'onDismissed'),
        );
      },
    ),
  ],
);
