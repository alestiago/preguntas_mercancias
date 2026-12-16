import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appPageHeaderComponent = WidgetbookComponent(
  name: 'AppPageHeader',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final linked = context.knobs.boolean(
          label: 'Linked account',
          initialValue: true,
        );
        final premium = context.knobs.boolean(
          label: 'Premium',
          initialValue: true,
        );
        final name = context.knobs.string(
          label: 'Name',
          initialValue: 'Lucía Gómez',
        );
        return UseCaseFrame(
          builder: (context) => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AppPageHeader(
              title: Text(linked ? name : 'Invitado'),
              badge: premium
                  ? AppPill(
                      style: AppPillStyle.premium(context),
                      child: const Text('Premium'),
                    )
                  : null,
              subtitleLeading: linked ? const Icon(Icons.mail_outline) : null,
              subtitle: Text(
                linked
                    ? 'lucia.gomez@example.com'
                    : 'Sesión anónima en este dispositivo.',
              ),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final size = context.knobs.double.slider(
          label: 'Style: title size',
          initialValue: 32,
          min: 20,
          max: 48,
        );
        final color = context.knobs.color(
          label: 'Style: title',
          initialValue: Colors.indigo,
        );
        return UseCaseFrame(
          builder: (_) => AppPageHeader(
            style: AppPageHeaderStyle(
              titleTextStyle: TextStyle(color: color, fontSize: size),
            ),
            title: const Text('Invitado'),
            subtitle: const Text('Sesión anónima en este dispositivo.'),
          ),
        );
      },
    ),
  ],
);
