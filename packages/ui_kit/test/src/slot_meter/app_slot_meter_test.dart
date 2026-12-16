import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  test('rejects invalid counts', () {
    expect(() => AppSlotMeter(count: 0, filled: 0), throwsAssertionError);
    expect(() => AppSlotMeter(count: 2, filled: 3), throwsAssertionError);
    expect(() => AppSlotMeter(count: 2, filled: -1), throwsAssertionError);
  });
  testWidgets('renders equal discrete slots and exposes the caller label', (
    tester,
  ) async {
    for (var filled = 0; filled <= 3; filled++) {
      await tester.pumpUiKit(
        SizedBox(
          width: 308,
          child: AppSlotMeter(
            count: 3,
            filled: filled,
            semanticLabel: '$filled de 3',
          ),
        ),
      );
      final boxes = find.descendant(
        of: find.byType(AppSlotMeter),
        matching: find.byType(DecoratedBox),
      );
      expect(boxes, findsNWidgets(3));
      for (var index = 0; index < 3; index++) {
        final box = tester.widget<DecoratedBox>(boxes.at(index));
        expect(
          (box.decoration as BoxDecoration).color,
          index < filled ? testTheme.colors.accent : testTheme.colors.track,
        );
        expect(tester.getSize(boxes.at(index)), const Size(100, 8));
      }
      expect(find.bySemanticsLabel('$filled de 3'), findsOneWidget);
    }
  });
  testWidgets('shrinks gaps in a narrow parent', (tester) async {
    await tester.pumpUiKit(
      const SizedBox(
        width: 30,
        child: AppSlotMeter(
          count: 10,
          filled: 4,
          style: AppSlotMeterStyle(gap: 12),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
