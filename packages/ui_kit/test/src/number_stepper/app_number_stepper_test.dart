import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

Widget stepper(int value, ValueChanged<int> onChanged) => AppNumberStepper(
  value: value,
  min: 1,
  max: 3,
  onChanged: onChanged,
  decrementIcon: const Icon(Icons.remove),
  incrementIcon: const Icon(Icons.add),
  semanticLabel: 'Preguntas',
);

void main() {
  testWidgets('lowers and raises the value', (tester) async {
    final changes = <int>[];
    await tester.pumpUiKit(stepper(2, changes.add));

    await tester.tap(find.byIcon(Icons.remove));
    await tester.tap(find.byIcon(Icons.add));

    expect(changes, [1, 3]);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('stops at its bounds', (tester) async {
    final changes = <int>[];
    await tester.pumpUiKit(stepper(1, changes.add));

    await tester.tap(find.byIcon(Icons.remove));

    expect(changes, isEmpty);
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.remove))).color,
      testTheme.colors.outlineStrong,
    );
  });

  testWidgets('reads its label and value', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(stepper(2, (_) {}));

    expect(find.bySemanticsLabel('Preguntas'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Preguntas')),
      matchesSemantics(label: 'Preguntas', value: '2'),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      AppNumberStepper(
        value: 2,
        min: 1,
        max: 3,
        onChanged: (_) {},
        decrementIcon: const Icon(Icons.remove),
        incrementIcon: const Icon(Icons.add),
        style: const AppNumberStepperStyle(
          valueTextStyle: TextStyle(color: Colors.purple),
        ),
      ),
    );

    final style = tester.renderedStyleOf('2');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, FontWeight.w600);
  });
}
