import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appOutcomeLayoutComponent = WidgetbookComponent(
  name: 'AppOutcomeLayout',
  useCases: [
    WidgetbookUseCase(
      name: 'Account linked',
      builder: (context) => _frame(
        (context) => AppOutcomeLayout(
          icon: const Icon(Icons.check),
          title: const Text('Cuenta vinculada'),
          message: const Text(
            'Todo lo que hiciste como invitado está ahora en lucia.gomez@example.com.',
          ),
          details: const AppCheckList(
            items: [
              AppCheckListItem(
                title: Text('Premium, a salvo hasta el 16 dic 2027.'),
              ),
              AppCheckListItem(title: Text('Tu progreso, guardado.')),
              AppCheckListItem(
                title: Text('¿Móvil nuevo? Entra y sigue donde lo dejaste.'),
              ),
            ],
          ),
          primaryAction: _button(context, 'Hecho'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Check email',
      builder: (context) => _frame(
        (context) => AppOutcomeLayout(
          icon: const Icon(Icons.mail_outline),
          title: const Text('Revisa tu correo'),
          message: const Text(
            'Te hemos enviado un enlace a lucia.gomez@example.com. Ábrelo en este móvil para terminar.\n\n¿No llega? Mira en spam o en promociones.',
          ),
          primaryAction: _button(
            context,
            'Abrir la app de correo',
            AppButtonKind.secondary,
          ),
          secondaryAction: _button(context, 'Reenviar', AppButtonKind.quiet),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Device limit',
      builder: (context) {
        var device = 'iPad';
        return _frame(
          (context) => StatefulBuilder(
            builder: (context, setState) {
              final colors = UiKitTheme.of(context).colors;
              return AppOutcomeLayout(
                icon: const Icon(Icons.devices),
                title: const Text('Límite alcanzado'),
                message: const Text(
                  'Elige en qué dispositivo quieres cerrar sesión para entrar aquí.',
                ),
                style: AppOutcomeLayoutStyle(
                  iconColor: colors.reviewText,
                  iconBackgroundColor: colors.reviewContainer,
                ),
                details: Column(
                  spacing: 12,
                  children: [
                    for (final name in ['Chrome', 'iPad'])
                      AppChoiceTile(
                        onTap: () {
                          setState(() => device = name);
                          showCallbackNotification(context, 'onTap', name);
                        },
                        state: name == device
                            ? AppChoiceState.selected
                            : AppChoiceState.idle,
                        child: Text(name),
                      ),
                  ],
                ),
                primaryAction: _button(context, 'Cerrar sesión en $device'),
                secondaryAction: _button(
                  context,
                  'Cancelar',
                  AppButtonKind.quiet,
                ),
              );
            },
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final background = context.knobs.color(
          label: 'Style: icon background',
          initialValue: const Color(0xFFF7EEE4),
        );
        final foreground = context.knobs.color(
          label: 'Style: icon',
          initialValue: const Color(0xFF8F5420),
        );
        return _frame(
          (context) => AppOutcomeLayout(
            icon: const Icon(Icons.logout),
            title: const Text('Se cerró tu sesión en este dispositivo'),
            message: const Text(
              'Tu cuenta se abrió en otro dispositivo y había llegado al límite de 3. Tu progreso y tu Premium siguen en tu cuenta.\n\n¿No has sido tú? Vuelve a entrar y cierra el que no reconozcas.',
            ),
            style: AppOutcomeLayoutStyle(
              iconColor: foreground,
              iconBackgroundColor: background,
            ),
            primaryAction: _button(context, 'Volver a entrar'),
            secondaryAction: _button(
              context,
              'Seguir como invitado',
              AppButtonKind.quiet,
            ),
          ),
        );
      },
    ),
  ],
);

Widget _frame(WidgetBuilder builder) => UseCaseFrame(
  scrollable: false,
  padding: EdgeInsets.zero,
  builder: (context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 390),
      child: builder(context),
    ),
  ),
);

Widget _button(
  BuildContext context,
  String label, [
  AppButtonKind kind = AppButtonKind.primary,
]) => AppButton(
  kind: kind,
  onPressed: () => showCallbackNotification(context, 'onPressed', label),
  child: Text(label),
);
