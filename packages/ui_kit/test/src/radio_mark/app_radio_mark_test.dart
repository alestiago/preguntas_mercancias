import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('only draws a dot when selected', (tester) async {
    for (final selected in [true, false]) {
      await tester.pumpUiKit(
        Center(
          child: AppRadioMark(
            selected: selected,
            style: const AppRadioMarkStyle(
              size: 26,
              selectedColor: Colors.purple,
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AppRadioMark)), const Size.square(26));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == Colors.purple,
        ),
        selected ? findsOneWidget : findsNothing,
      );
    }
  });
  testWidgets('explicit marks fit a choice without a second marker', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpUiKit(
      AppChoiceTile(
        marker: const AppRadioMark(selected: true),
        state: AppChoiceState.selected,
        onTap: () => taps++,
        child: const Text('Tablet'),
      ),
    );
    expect(tester.getSize(find.byType(AppRadioMark)), const Size.square(22));
    await tester.tap(find.byType(AppRadioMark));
    expect(taps, 1);
  });
}
