import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its slots', (tester) async {
    await tester.pumpUiKit(
      const AppListRow(
        title: Text('Simulacro'),
        subtitle: Text('30 preguntas'),
        trailing: Text('31'),
      ),
    );

    expect(tester.renderedStyleOf('Simulacro').fontWeight, FontWeight.w500);
    expect(
      tester.renderedStyleOf('30 preguntas').color,
      testTheme.colors.onSurfaceMuted,
    );
    expect(tester.renderedStyleOf('31').fontWeight, FontWeight.w600);
  });

  testWidgets('a tappable row shows a chevron and calls back', (tester) async {
    var taps = 0;
    await tester.pumpUiKit(
      AppListRow(title: const Text('Historial'), onTap: () => taps += 1),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await tester.tap(find.text('Historial'));
    expect(taps, 1);
  });

  testWidgets('a row may hide its chevron', (tester) async {
    await tester.pumpUiKit(
      AppListRow(
        title: const Text('Mezclar'),
        onTap: () {},
        showsChevron: false,
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('a plain row shows no chevron', (tester) async {
    await tester.pumpUiKit(const AppListRow(title: Text('Versión')));

    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('is read as one item', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      AppListRow(
        title: const Text('Repasar fallos'),
        subtitle: const Text('Vuelven'),
        trailing: const Text('31'),
        onTap: () {},
      ),
    );

    expect(
      tester.getSemantics(find.byType(AppListRow)),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'Repasar fallos\nVuelven\n31',
      ),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppListRow(
        title: Text('Simulacro'),
        style: AppListRowStyle(titleTextStyle: TextStyle(color: Colors.red)),
      ),
    );

    final style = tester.renderedStyleOf('Simulacro');
    expect(style.color, Colors.red);
    expect(style.fontWeight, FontWeight.w500);
  });
}
