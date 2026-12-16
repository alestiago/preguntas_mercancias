import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/callback_notification.dart';
import '../../../../support/use_case_frame.dart';

final appStepListComponent = WidgetbookComponent(
  name: 'AppStepList',
  useCases: [
    WidgetbookUseCase(
      name: 'Account progress',
      builder: (context) {
        final premium = context.knobs.boolean(
          label: 'Premium',
          initialValue: true,
        );
        final linked = context.knobs.boolean(label: 'Linked account');
        return UseCaseFrame(
          builder: (context) {
            final theme = UiKitTheme.of(context);
            final colors = theme.colors;
            final completed = (premium ? 1 : 0) + (linked ? 1 : 0);
            final name = linked ? 'Lucía Gómez' : 'Invitado';
            final badge = AppPill(
              style: AppPillStyle.premium(context),
              child: const Text('Premium'),
            );
            return ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: AppSurface(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (completed == 2)
                      AppListRow(
                        title: Wrap(spacing: 8, children: [Text(name), badge]),
                        subtitle: const Text('lucia.gomez@example.com'),
                        onTap: () => showCallbackNotification(
                          context,
                          'onTap',
                          'Cuenta',
                        ),
                      )
                    else ...[
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(
                            name,
                            style: theme.typography.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (premium) badge,
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Completa tu cuenta · $completed de 2',
                        style: theme.typography.label.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppProgressBar(
                        segments: [
                          AppProgressSegment(
                            value: completed,
                            color: colors.accent,
                          ),
                        ],
                        total: 2,
                        style: const AppProgressBarStyle(height: 6),
                      ),
                      const SizedBox(height: 4),
                      AppStepList(
                        steps: [
                          AppStep(
                            state: premium
                                ? AppStepState.done
                                : AppStepState.current,
                            semanticLabel: premium
                                ? 'Paso 1 completado'
                                : 'Paso 1 actual',
                            markerStyle: premium
                                ? null
                                : AppStepMarkerStyle(
                                    currentBorderColor: colors.premiumAccent,
                                    currentColor: colors.onPremiumContainer,
                                    backgroundColor: colors.premiumContainer,
                                  ),
                            title: Text(
                              premium ? 'Premium activo' : 'Hazte Premium',
                            ),
                            subtitle: Text(
                              premium
                                  ? 'Hasta el 16 dic 2027.'
                                  : 'Todo desbloqueado durante un año.',
                            ),
                            onTap: premium
                                ? null
                                : () => showCallbackNotification(
                                    context,
                                    'onTap',
                                    'Premium',
                                  ),
                          ),
                          AppStep(
                            state: linked
                                ? AppStepState.done
                                : premium
                                ? AppStepState.current
                                : AppStepState.upcoming,
                            semanticLabel: linked
                                ? 'Paso 2 completado'
                                : premium
                                ? 'Paso 2 actual'
                                : 'Paso 2 pendiente',
                            title: Text(
                              linked
                                  ? 'Cuenta de Google vinculada'
                                  : 'Protege tu Premium con Google',
                            ),
                            subtitle: Text(
                              linked ? 'lucia.gomez@example.com' : 'Ahora tu progreso y tu configuración solo están en este móvil.',
                            ),
                            action: premium && !linked
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: AppSpacing.space8,
                                    children: [
                                      AppContinueWithGoogleButton(
                                        onPressed: () =>
                                            showCallbackNotification(
                                              context,
                                              'onPressed',
                                              'Google',
                                            ),
                                        child: const Text(
                                          'Continuar con Google',
                                        ),
                                      ),
                                      AppContinueWithEmailButton(
                                        onPressed: () =>
                                            showCallbackNotification(
                                              context,
                                              'onPressed',
                                              'Correo',
                                            ),
                                        child: const Text(
                                          'Usar mi correo electrónico',
                                        ),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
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
