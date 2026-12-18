import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('a slot without an icon reserves no leading space', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppEmptySlot(title: Text('Libre'), subtitle: Text('Disponible')),
    );
    final start =
        tester.getTopLeft(find.byType(AppEmptySlot)).dx + AppSpacing.space12;
    expect(tester.getTopLeft(find.text('Libre')).dx, start);
    expect(tester.getTopLeft(find.text('Disponible')).dx, start);
  });

  testWidgets('an informational slot has no tap target or chevron', (
    tester,
  ) async {
    await tester.pumpUiKit(
      const AppEmptySlot(icon: Icon(Icons.add), title: Text('Libre')),
    );
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(
      tester.renderedStyleOf('Libre').color,
      testTheme.colors.onSurfaceMuted,
    );
  });
  testWidgets(
    'an actionable slot highlights the title and responds across the row',
    (tester) async {
      var taps = 0;
      await tester.pumpUiKit(
        AppEmptySlot(
          icon: const Icon(Icons.add),
          title: const Text('Crear'),
          subtitle: const Text('Nueva plantilla'),
          onTap: () => taps++,
        ),
      );
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(tester.renderedStyleOf('Crear').color, testTheme.colors.accent);
      await tester.tap(find.text('Nueva plantilla'));
      expect(taps, 1);
    },
  );
}
