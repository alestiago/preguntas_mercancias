import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

Widget stepper(
  double value,
  ValueChanged<double> onChanged, {
  ClosedRange<double> range = const ClosedRange(1, 3),
  double step = 1,
  Widget? valueLabel,
}) => AppNumberStepper(
  value: AppNumberStepperValue(value: value, range: range, step: step),
  onChanged: onChanged,
  decrementIcon: const Icon(Icons.remove),
  incrementIcon: const Icon(Icons.add),
  valueLabel: valueLabel,
  semanticLabel: 'Preguntas',
);

void main() {
  group(AppNumberStepperValue, () {
    test('moves by its step', () {
      final value = AppNumberStepperValue(
        value: -0.25,
        range: const ClosedRange(-1, 0),
        step: 0.25,
      );

      expect(value.decremented, -0.5);
      expect(value.incremented, 0);
    });

    test('stops at a bound that a step would pass', () {
      final value = AppNumberStepperValue(
        value: 2.5,
        range: const ClosedRange(1, 3),
        step: 2,
      );

      expect(value.decremented, 1);
      expect(value.incremented, 3);
    });

    test('moves by decimal steps without rounding errors', () {
      final value = AppNumberStepperValue(
        value: 0.2,
        range: const ClosedRange(0, 1),
        step: 0.1,
      );

      expect(value.incremented, 0.3);
    });

    test('can move only away from the bound it is at', () {
      final atMin = AppNumberStepperValue(
        value: 1,
        range: const ClosedRange(1, 3),
      );
      final atMax = AppNumberStepperValue(
        value: 3,
        range: const ClosedRange(1, 3),
      );

      expect((atMin.canDecrement, atMin.canIncrement), (false, true));
      expect((atMax.canDecrement, atMax.canIncrement), (true, false));
    });

    test('rejects a value outside its range', () {
      expect(
        () => AppNumberStepperValue(value: 4, range: const ClosedRange(1, 3)),
        throwsA(isA<AssertionError>()),
      );
    });

    test('rejects a step that is not above zero', () {
      expect(
        () => AppNumberStepperValue(
          value: 2,
          range: const ClosedRange(1, 3),
          step: 0,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('equals another with the same value, range and step', () {
      AppNumberStepperValue value(double step) => AppNumberStepperValue(
        value: 2,
        range: const ClosedRange(1, 3),
        step: step,
      );

      expect(value(1), value(1));
      expect(value(1), isNot(value(0.5)));
    });
  });

  group(AppNumberStepper, () {
    testWidgets('lowers and raises the value', (tester) async {
      final changes = <double>[];
      await tester.pumpUiKit(stepper(2, changes.add));

      await tester.tap(find.byIcon(Icons.remove));
      await tester.tap(find.byIcon(Icons.add));

      expect(changes, [1, 3]);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('moves by its step', (tester) async {
      final changes = <double>[];
      await tester.pumpUiKit(
        stepper(
          -0.25,
          changes.add,
          range: const ClosedRange(-1, 0),
          step: 0.25,
        ),
      );

      await tester.tap(find.byIcon(Icons.remove));
      await tester.tap(find.byIcon(Icons.add));

      expect(changes, [-0.5, 0]);
      expect(find.text('-0.25'), findsOneWidget);
    });

    testWidgets('stops at its bounds', (tester) async {
      final changes = <double>[];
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

      expect(
        tester.getSemantics(find.bySemanticsLabel('Preguntas')),
        matchesSemantics(label: 'Preguntas', value: '2'),
      );
      semantics.dispose();
    });

    testWidgets('shows and reads its value label instead of the value', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpUiKit(
        stepper(
          -0.25,
          (_) {},
          range: const ClosedRange(-1, 0),
          step: 0.25,
          valueLabel: const Text('−0,25'),
        ),
      );

      expect(find.text('−0,25'), findsOneWidget);
      expect(find.text('-0.25'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Preguntas'))),
        matchesSemantics(label: 'Preguntas\n−0,25'),
      );
      semantics.dispose();
    });

    testWidgets('styles its value label', (tester) async {
      await tester.pumpUiKit(stepper(2, (_) {}, valueLabel: const Text('dos')));

      expect(tester.renderedStyleOf('dos').fontWeight, FontWeight.w600);
    });

    testWidgets('merges its style over the defaults', (tester) async {
      await tester.pumpUiKit(
        AppNumberStepper(
          value: AppNumberStepperValue(
            value: 2,
            range: const ClosedRange(1, 3),
          ),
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
  });
}
