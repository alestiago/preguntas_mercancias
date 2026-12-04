import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

Material tileMaterial(WidgetTester tester) => tester.widget<Material>(
  find.descendant(
    of: find.byType(AppChoiceTile),
    matching: find.byType(Material),
  ),
);

Widget tile(AppChoiceState state, {VoidCallback? onTap}) => AppChoiceTile(
  marker: const Text('A'),
  state: state,
  onTap: onTap,
  trailing: const Icon(Icons.check),
  child: const Text('Valora la apertura de ojos'),
);

void main() {
  testWidgets('an idle choice has a hairline outline', (tester) async {
    await tester.pumpUiKit(tile(AppChoiceState.idle));

    final shape = tileMaterial(tester).shape! as RoundedRectangleBorder;
    expect(shape.side.color, testTheme.colors.outline);
    expect(shape.side.width, AppLayout.hairline);
    expect(tileMaterial(tester).color, testTheme.colors.surface);
    expect(tester.renderedStyleOf('A').color, testTheme.colors.onSurfaceMuted);
  });

  testWidgets('a correct choice is tinted with the correct color', (
    tester,
  ) async {
    await tester.pumpUiKit(tile(AppChoiceState.correct));

    final shape = tileMaterial(tester).shape! as RoundedRectangleBorder;
    expect(shape.side.color, testTheme.colors.correct);
    expect(tileMaterial(tester).color, testTheme.colors.correctContainer);
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.check))).color,
      testTheme.colors.correct,
    );
    expect(tester.renderedStyleOf('A').color, testTheme.colors.surface);
  });

  testWidgets('an incorrect choice is tinted with the incorrect color', (
    tester,
  ) async {
    await tester.pumpUiKit(tile(AppChoiceState.incorrect));

    final shape = tileMaterial(tester).shape! as RoundedRectangleBorder;
    expect(shape.side.color, testTheme.colors.incorrect);
    expect(tileMaterial(tester).color, testTheme.colors.incorrectContainer);
  });

  testWidgets('a selected choice has an accent outline', (tester) async {
    await tester.pumpUiKit(tile(AppChoiceState.selected));

    final shape = tileMaterial(tester).shape! as RoundedRectangleBorder;
    expect(shape.side.color, testTheme.colors.accent);
    expect(tileMaterial(tester).color, testTheme.colors.surface);
  });

  testWidgets('without a marker it shows a radio button', (tester) async {
    await tester.pumpUiKit(
      const AppChoiceTile(
        state: AppChoiceState.selected,
        child: Text('Examen oficial'),
      ),
    );

    expect(find.text('A'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            (widget.decoration as BoxDecoration).color ==
                testTheme.colors.accent,
      ),
      findsOneWidget,
    );
  });

  testWidgets('calls back and reports its selection', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpUiKit(
      tile(AppChoiceState.selected, onTap: () => taps += 1),
    );

    await tester.tap(find.byType(AppChoiceTile));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(AppChoiceTile)),
      matchesSemantics(
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'A\nValora la apertura de ojos',
      ),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppChoiceTile(
        marker: Text('A'),
        style: AppChoiceTileStyle(textStyle: TextStyle(color: Colors.purple)),
        child: Text('Respuesta'),
      ),
    );

    final style = tester.renderedStyleOf('Respuesta');
    expect(style.color, Colors.purple);
    expect(style.fontSize, testTheme.typography.body.fontSize);
  });
}
