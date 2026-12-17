import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/component_library.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../src/widgetbook_app.dart';

const _route = '/?path=quiz_app/lib/src/settings/settingspage/account-progress';

void main() {
  Future<WidgetbookState> openSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const QuizWidgetbookApp(initialRoute: _route));
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Estudio'), findsOneWidget);
    return WidgetbookState.of(tester.element(find.byType(SettingsView)));
  }

  testWidgets(
    'Premium and account linking change independently on the same page',
    (tester) async {
      final state = await openSettings(tester);
      expect(find.text('Cuenta sin vincular'), findsOneWidget);
      expect(find.text('Completa tu cuenta · 0 de 2'), findsOneWidget);
      final marker = find.byType(AppStepMarker).first;
      final colors = UiKitTheme.of(tester.element(marker)).colors;
      final pending = tester.widget<AppStepMarker>(marker);
      expect(pending.state, AppStepState.current);
      expect(pending.style?.currentBorderColor, colors.premium);
      expect(pending.style?.currentColor, colors.premium);
      expect(find.byType(PremiumBadge), findsNothing);
      expect(find.byType(AppContinueWithGoogleButton), findsNothing);

      state.updateQueryField(
        group: 'knobs',
        field: 'Linked account',
        value: 'true',
      );
      await tester.pumpAndSettle();
      expect(find.text('Completa tu cuenta · 1 de 2'), findsOneWidget);
      expect(find.text('Cuenta sin vincular'), findsNothing);
      expect(find.text('Cuenta de Google vinculada'), findsOneWidget);
      expect(find.text('Hazte Premium'), findsOneWidget);
      expect(find.byType(PremiumBadge), findsNothing);

      state.updateQueryField(group: 'knobs', field: 'Premium', value: 'true');
      await tester.pumpAndSettle();
      expect(find.byType(AppStepList), findsNothing);
      expect(find.text('Lucía Gómez'), findsOneWidget);
      expect(find.text('lucia.gomez@example.com'), findsOneWidget);
      expect(find.byType(PremiumBadge), findsOneWidget);

      state.updateQueryField(
        group: 'knobs',
        field: 'Linked account',
        value: 'false',
      );
      await tester.pumpAndSettle();
      expect(find.text('Cuenta sin vincular'), findsOneWidget);
      expect(find.text('Premium activo'), findsOneWidget);
      expect(find.byType(PremiumBadge), findsOneWidget);
      final active = tester.widget<AppStepMarker>(marker);
      expect(active.state, AppStepState.done);
      expect(active.style?.doneColor, colors.premium);
      expect(find.text('Completa tu cuenta · 1 de 2'), findsOneWidget);
      expect(find.text('Protege tu Premium'), findsOneWidget);
      expect(find.byType(AppContinueWithGoogleButton), findsOneWidget);
      expect(find.byType(AppContinueWithEmailButton), findsOneWidget);
    },
  );

  for (final (button, provider, linkedTitle) in [
    (AppContinueWithGoogleButton, 'Google', 'Cuenta de Google vinculada'),
    (AppContinueWithEmailButton, 'Email', 'Correo electrónico vinculado'),
  ]) {
    testWidgets(
      'a free user can link via $provider before activating Premium',
      (tester) async {
        void checkProviderIcon({required bool premium}) {
          final icon = find.byKey(const ValueKey('linked-google-icon'));
          if (provider == 'Google') {
            final email = find.text('lucia.gomez@example.com');
            expect(tester.getSize(icon), Size.square(premium ? 12 : 14));
            expect(
              tester.getRect(email).left - tester.getRect(icon).right,
              closeTo(premium ? 6 : 4, 0.01),
            );
          } else {
            expect(icon, findsNothing);
          }
        }

        final state = await openSettings(tester);
        final link = find.text('Vincula tu cuenta');
        final buy = find.text('Hazte Premium');
        expect(tester.getTopLeft(buy).dy, lessThan(tester.getTopLeft(link).dy));
        expect(
          tester.widget<AppStepMarker>(find.byType(AppStepMarker).last).state,
          AppStepState.current,
        );

        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.byType(AppContinueWithGoogleButton), findsOneWidget);
        expect(find.byType(AppContinueWithEmailButton), findsOneWidget);
        expect(find.text('Completa tu cuenta · 0 de 2'), findsOneWidget);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.byType(button), findsNothing);

        await tester.tap(link);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(button));
        await tester.pumpAndSettle();
        expect(find.text(linkedTitle), findsOneWidget);
        checkProviderIcon(premium: false);
        expect(find.text('Completa tu cuenta · 1 de 2'), findsOneWidget);
        expect(find.byType(PremiumBadge), findsNothing);
        expect(find.byType(button), findsNothing);
        final knobs = FieldCodec.decodeQueryGroup(state.queryParams['knobs']);
        expect(knobs['Linked via'], provider);
        expect(knobs['Linked account'], 'true');
        await tester.tap(buy);
        await tester.pumpAndSettle();
        expect(find.byType(AppStepList), findsNothing);
        expect(find.byType(PremiumBadge), findsOneWidget);
        checkProviderIcon(premium: true);
        final name = tester.getRect(find.text('Lucía Gómez'));
        final badge = tester.getRect(find.byType(PremiumBadge));
        final email = tester.getRect(find.text('lucia.gomez@example.com'));
        expect(badge.size, const Size.square(18));
        expect(badge.left - name.right, closeTo(6, 0.01));
        expect(email.top - name.bottom, closeTo(5, 0.01));

        await tester.tap(find.text('Lucía Gómez'));
        await tester.pumpAndSettle();
        expect(find.byType(AccountView), findsOneWidget);
        expect(
          tester.widget<AccountView>(find.byType(AccountView)).method,
          provider == 'Google' ? AccountMethod.google : AccountMethod.email,
        );
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('Ajustes'), findsOneWidget);
        checkProviderIcon(premium: true);
      },
    );
  }

  testWidgets(
    'preview actions update the knobs without an account or a purchase',
    (tester) async {
      final state = await openSettings(tester);
      await tester.tap(find.text('Hazte Premium'));
      await tester.pumpAndSettle();
      expect(find.text('Premium activo'), findsOneWidget);
      await tester.tap(find.byType(AppContinueWithEmailButton));
      await tester.pumpAndSettle();
      expect(find.byType(AppStepList), findsNothing);
      expect(find.text('Lucía Gómez'), findsOneWidget);
      await tester.tap(find.byType(AppSwitch));
      await tester.pumpAndSettle();
      expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isFalse);
      expect(
        FieldCodec.decodeQueryGroup(state.queryParams['knobs']),
        containsPair('Shuffle answers', 'false'),
      );
      state.updateQueryField(group: 'knobs', field: 'Premium', value: 'false');
      await tester.pumpAndSettle();
      expect(find.text('Correo electrónico vinculado'), findsOneWidget);
    },
  );

  testWidgets('optional settings and reset state follow their knobs', (
    tester,
  ) async {
    final state = await openSettings(tester);
    expect(find.text('Fuente de las preguntas'), findsNothing);
    for (final field in [
      'Show glossary',
      'Question credits',
      'Reset in progress',
    ]) {
      state.updateQueryField(group: 'knobs', field: field, value: 'true');
    }
    await tester.pump();
    expect(find.byType(AppLoadingIndicator), findsOneWidget);
    expect(find.text('Glosario'), findsOneWidget);
    expect(find.text('Fuente de las preguntas'), findsOneWidget);
    expect(find.text('Plantillas de simulacro'), findsOneWidget);
  });
}
