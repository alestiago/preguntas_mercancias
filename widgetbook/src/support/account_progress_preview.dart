import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart'
    show AccountMethod, PremiumBadge;
import 'package:ui_kit/gen/assets.gen.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../fixtures/widgetbook_fixtures.dart';
import 'account_preview.dart';
import 'callback_notification.dart';

const _premium = 'Premium';
const _linked = 'Linked account';
const _provider = 'Linked via';

/// Variant C shared by the standalone step list and the full settings screen.
/// Only the story's query changes when a visitor tries a purchase or sign-in.
Widget accountProgressPreview(
  BuildContext context, {
  required bool initialPremium,
}) {
  final premium = context.knobs.boolean(
    label: _premium,
    initialValue: initialPremium,
  );
  final linked = context.knobs.boolean(label: _linked);
  final provider = context.knobs.object.segmented(
    label: _provider,
    options: const ['Google', 'Email'],
    initialOption: 'Google',
  );

  final state = WidgetbookState.of(context);
  void update(String field, Object value) => state.updateQueryField(
    group: 'knobs',
    field: field,
    value: value.toString(),
  );

  var expanded = false;
  return StatefulBuilder(
    builder: (context, setState) {
      final canExpand = !premium && !linked;
      final showSignIn = !linked && (premium || expanded);
      void link(String method) {
        update(_provider, method);
        update(_linked, true);
        showCallbackNotification(context, 'onLinkAccount', method);
      }

      const profile = WidgetbookFixtures.account;
      final theme = UiKitTheme.of(context);
      final colors = theme.colors;
      final completed = (premium ? 1 : 0) + (linked ? 1 : 0);
      final name = linked ? profile.name : 'Cuenta sin vincular';
      Widget linkedEmail() {
        final email = Text(profile.email);
        if (provider != 'Google') return email;
        final iconSize = premium ? 12.0 : 14.0;

        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: premium ? 6 : AppSpacing.space4,
          children: [
            UiKitAssets.icons.google.svg(
              key: const ValueKey('linked-google-icon'),
              width: iconSize,
              height: iconSize,
              // The incomplete card already names Google in the step title.
              semanticsLabel: premium ? 'Sesión iniciada con Google' : null,
              excludeFromSemantics: !premium,
            ),
            Flexible(child: email),
          ],
        );
      }

      if (completed == 2) {
        return AppListRow(
          style: AppListRowStyle(
            padding: const EdgeInsets.symmetric(vertical: 14),
            titleTextStyle: theme.typography.bodyLarge.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: colors.onSurface,
            ),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Flexible(child: Text(name)),
              const PremiumBadge(size: 18),
            ],
          ),
          subtitle: Padding(
            // AppListRow already separates title and subtitle by 2.
            padding: const EdgeInsets.only(top: 3),
            child: linkedEmail(),
          ),
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (routeContext) => AccountPreview(
                method: provider == 'Google'
                    ? AccountMethod.google
                    : AccountMethod.email,
                onBack: () => Navigator.of(routeContext).pop(),
              ),
            ),
          ),
        );
      }
      return AppSurface(
        style: const AppSurfaceStyle(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.space16,
            AppSpacing.space16,
            AppSpacing.space16,
            AppSpacing.space8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                if (premium) const PremiumBadge(),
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
                AppProgressSegment(value: completed, color: colors.accent),
              ],
              total: 2,
              style: const AppProgressBarStyle(height: 6),
            ),
            const SizedBox(height: 4),
            AppStepList(
              steps: [
                AppStep(
                  state: premium ? AppStepState.done : AppStepState.current,
                  semanticLabel: premium
                      ? 'Paso 1 completado'
                      : 'Paso 1 disponible',
                  markerStyle: AppStepMarkerStyle(
                    currentBorderColor: colors.premium,
                    currentColor: colors.premium,
                    backgroundColor: Color.lerp(
                      colors.surface,
                      colors.premium,
                      0.08,
                    ),
                    doneColor: colors.premium,
                    doneForegroundColor: colors.onPremium,
                  ),
                  title: Text(premium ? 'Premium activo' : 'Hazte Premium'),
                  subtitle: Text(
                    premium
                        ? profile.premiumUntil
                        : 'Todo desbloqueado durante un año.',
                  ),
                  onTap: premium
                      ? null
                      : () {
                          update(_premium, true);
                          showCallbackNotification(
                            context,
                            'onActivatePremium',
                          );
                        },
                ),
                AppStep(
                  state: linked ? AppStepState.done : AppStepState.current,
                  semanticLabel: linked
                      ? 'Paso 2 completado'
                      : canExpand
                      ? (expanded
                            ? 'Paso 2, ocultar opciones'
                            : 'Paso 2, mostrar opciones')
                      : 'Paso 2 disponible',
                  title: Text(
                    linked
                        ? (provider == 'Google'
                              ? 'Cuenta de Google vinculada'
                              : 'Correo electrónico vinculado')
                        : premium
                        ? 'Protege tu Premium'
                        : 'Vincula tu cuenta',
                  ),
                  subtitle: linked
                      ? linkedEmail()
                      : Text(
                          premium
                              ? 'Vincula tu cuenta para conservarla en tus dispositivos'
                              : 'Accede con Google o con tu correo electrónico.',
                        ),
                  onTap: canExpand
                      ? () => setState(() => expanded = !expanded)
                      : null,
                  action: showSignIn
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.space8,
                          children: [
                            AppContinueWithGoogleButton(
                              onPressed: () => link('Google'),
                              child: const Text('Continuar con Google'),
                            ),
                            AppContinueWithEmailButton(
                              onPressed: () => link('Email'),
                              child: const Text('Usar mi correo electrónico'),
                            ),
                          ],
                        )
                      : null,
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
