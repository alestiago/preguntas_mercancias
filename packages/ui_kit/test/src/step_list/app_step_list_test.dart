import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('numbers by position even when a later step is complete', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppStepList(
        steps: [
          AppStep(state: AppStepState.current, title: Text('Activar')),
          AppStep(state: AppStepState.done, title: Text('Vincular')),
          AppStep(state: AppStepState.upcoming, title: Text('Guardar')),
        ],
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(
      tester.renderedStyleOf('Vincular').color,
      testTheme.colors.onSurfaceMuted,
    );
    expect(tester.renderedStyleOf('Activar').color, testTheme.colors.onSurface);
  });
  testWidgets('keeps the action separate from the row callback', (
    tester,
  ) async {
    var taps = 0;
    var actions = 0;
    await tester.pumpUiKit(
      SizedBox(
        width: 280,
        child: AppStepList(
          steps: [
            AppStep(state: AppStepState.done, title: const Text('Inicio')),
            AppStep(
              state: AppStepState.current,
              title: const Text('Acceso'),
              subtitle: const Text('Elige cómo continuar'),
              onTap: () => taps++,
              action: AppButton(
                onPressed: () => actions++,
                child: const Text('Correo'),
              ),
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await tester.tap(find.text('Correo'));
    await tester.tap(find.text('Elige cómo continuar'));
    await tester.tap(find.text('Inicio'));
    expect(taps, 1);
    expect(actions, 1);
    final button = tester.getRect(find.byType(AppButton));
    final list = tester.getRect(find.byType(AppStepList));
    expect(button.left, list.left);
    expect(button.right, list.right);
    expect(button.bottom, list.bottom);
    expect(button.left, tester.getTopLeft(find.byType(AppStepMarker).last).dx);
  });
}
