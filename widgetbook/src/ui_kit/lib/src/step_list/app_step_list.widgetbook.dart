import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/account_progress_preview.dart';
import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appStepListComponent = WidgetbookComponent(
  name: 'AppStepList',
  useCases: [
    WidgetbookUseCase(
      name: 'Account progress',
      builder: (context) {
        final account = accountProgressPreview(context, initialPremium: true);
        return UseCaseFrame(
          builder: (_) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: account,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) => UseCaseFrame(
        builder: (_) => const AppStepList(
          steps: [
            AppStep(state: AppStepState.done, title: Text('Elige un tema')),
            AppStep(
              state: AppStepState.current,
              title: Text('Practica'),
              subtitle: Text('Responde a diez preguntas.'),
            ),
            AppStep(
              state: AppStepState.upcoming,
              title: Text('Revisa tus errores'),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final spacing = context.knobs.double.slider(
          label: 'Style: spacing',
          initialValue: 16,
          min: 8,
          max: 28,
        );
        final color = context.knobs.color(
          label: 'Style: title',
          initialValue: Colors.indigo,
        );
        return UseCaseFrame(
          builder: (context) => AppStepList(
            style: AppStepListStyle(
              spacing: spacing,
              titleTextStyle: TextStyle(color: color),
            ),
            steps: [
              AppStep(
                state: AppStepState.current,
                title: const Text('Elige un tema'),
                onTap: () => showCallbackNotification(context, 'onTap'),
              ),
              const AppStep(
                state: AppStepState.upcoming,
                title: Text('Practica'),
              ),
            ],
          ),
        );
      },
    ),
  ],
);
