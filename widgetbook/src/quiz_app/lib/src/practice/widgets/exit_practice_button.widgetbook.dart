import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../support/callback_notification.dart';
import '../../../../../support/use_case_frame.dart';

final exitPracticeIconButtonComponent = WidgetbookComponent(
  name: 'ExitPracticeIconButton',
  useCases: [
    WidgetbookUseCase(
      name: 'Pause or discard flow',
      builder: (_) => UseCaseFrame(
        builder: (context) => Center(
          child: ExitPracticeIconButton(
            onPressed: () async {
              final choice = await showExitSimulacroDialog(context);
              if (context.mounted && choice != null) {
                showCallbackNotification(context, choice.name);
              }
            },
          ),
        ),
      ),
    ),
  ],
);
