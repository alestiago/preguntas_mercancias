import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles the selected segment apart', (tester) async {
    await tester.pumpUiKit(
      AppSegmentedControl(
        segments: const [Text('Simulacros'), Text('Respuestas')],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    );

    expect(tester.renderedStyleOf('Simulacros').fontWeight, FontWeight.w600);
    expect(
      tester.renderedStyleOf('Respuestas').color,
      testTheme.colors.onSurfaceMuted,
    );
  });

  testWidgets('reports the tapped segment', (tester) async {
    int? selected;
    await tester.pumpUiKit(
      AppSegmentedControl(
        segments: const [Text('Simulacros'), Text('Respuestas')],
        selectedIndex: 0,
        onChanged: (index) => selected = index,
      ),
    );

    await tester.tap(find.text('Respuestas'));
    expect(selected, 1);
  });

  testWidgets('reports which segment is selected', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      AppSegmentedControl(
        segments: const [Text('Simulacros'), Text('Respuestas')],
        selectedIndex: 1,
        onChanged: (_) {},
      ),
    );

    expect(
      tester.getSemantics(find.text('Respuestas')),
      matchesSemantics(
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'Respuestas',
      ),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      AppSegmentedControl(
        segments: const [Text('A'), Text('B')],
        selectedIndex: 0,
        onChanged: (_) {},
        style: const AppSegmentedControlStyle(
          selectedTextStyle: TextStyle(color: Colors.purple),
        ),
      ),
    );

    final style = tester.renderedStyleOf('A');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, FontWeight.w600);
  });
}
