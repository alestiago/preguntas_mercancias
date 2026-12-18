import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/component_library.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../src/widgetbook_app.dart';

const _route = '/?path=quiz_app/lib/src/settings/accountview/linked-premium';

void main() {
  Future<WidgetbookState> openAccount(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const QuizWidgetbookApp(initialRoute: _route));
    await tester.pumpAndSettle();
    expect(find.text('Lucía Gómez'), findsOneWidget);
    return WidgetbookState.of(tester.element(find.byType(AccountView)));
  }

  Future<void> reveal(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      find.textContaining(label),
      180,
      scrollable: find
          .descendant(
            of: find.byType(AccountView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('closing remote sessions frees slots and keeps this device', (
    tester,
  ) async {
    final state = await openAccount(tester);
    final meter = find.byType(AppSlotMeter);
    expect(tester.widget<AppSlotMeter>(meter).count, 2);
    expect(tester.widget<AppSlotMeter>(meter).filled, 2);
    expect(find.text('2 de 2'), findsOneWidget);
    expect(find.textContaining('Para entrar en otro'), findsOneWidget);
    expect(find.byType(AppEmptySlot), findsNothing);
    expect(find.text('Cerrar sesión en los demás'), findsNothing);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(tester.widget<AppSlotMeter>(meter).filled, 1);
    expect(find.byType(AppEmptySlot), findsOneWidget);
    expect(find.text('1 de 2'), findsOneWidget);
    expect(find.text('Hueco libre'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppEmptySlot),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );
    expect(find.textContaining('Para entrar en otro'), findsNothing);
    expect(find.text('Chrome · Mac'), findsNothing);
    expect(find.text('Cerrar sesión en los demás'), findsNothing);
    expect(tester.widget<AccountView>(find.byType(AccountView)).changesLeft, 1);

    state.updateQueryField(
      group: 'knobs',
      field: 'Initial sessions',
      value: '1',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AccountView>(find.byType(AccountView))
          .devices
          .single
          .current,
      isTrue,
    );
    expect(find.byType(AppEmptySlot), findsOneWidget);
    state.updateQueryField(
      group: 'knobs',
      field: 'Initial sessions',
      value: '2',
    );
    await tester.pumpAndSettle();
    expect(find.text('2 de 2'), findsOneWidget);
    expect(find.byType(AppEmptySlot), findsNothing);
  });

  testWidgets('purchase, method and destructive actions are previews', (
    tester,
  ) async {
    await openAccount(tester);
    await reveal(tester, 'Te quedan 365 días de Premium');
    expect(find.text('Te quedan 365 días de Premium'), findsOneWidget);
    expect(find.text('9,99 €'), findsOneWidget);
    await reveal(tester, 'Eliminar cuenta');
    expect(find.text('Google'), findsOneWidget);
    await tester.tap(find.text('Eliminar cuenta'));
    await tester.pumpAndSettle();
    expect(find.byType(AppConfirmDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.byType(AppConfirmDialog), findsNothing);
    await tester.tap(find.text('Cerrar sesión en este dispositivo'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AppConfirmDialog),
        matching: find.text('Cerrar sesión'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('onSignOut called'), findsOneWidget);
  });
}
