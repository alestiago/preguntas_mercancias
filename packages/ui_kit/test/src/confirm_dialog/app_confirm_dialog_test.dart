import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  final results = <bool>[];
  setUp(results.clear);

  Future<void> openDialog(
    WidgetTester tester, {
    AppConfirmDialogStyle? style,
  }) async {
    await tester.pumpUiKit(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await AppConfirmDialog.show(
              context,
              title: const Text('Title'),
              content: const Text('Content'),
              cancelLabel: const Text('Cancel'),
              confirmLabel: const Text('Confirm'),
              style: style,
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('completes with true when confirmed', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(results, [true]);
    expect(find.text('Title'), findsNothing);
  });

  testWidgets('completes with false when cancelled', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(results, [false]);
  });

  testWidgets('completes with false when dismissed', (tester) async {
    await openDialog(tester);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    expect(results, [false]);
  });

  testWidgets('applies its style to the slots', (tester) async {
    await openDialog(
      tester,
      style: const AppConfirmDialogStyle(
        titleTextStyle: TextStyle(color: Colors.purple),
        contentTextStyle: TextStyle(color: Colors.orange),
        cancelColor: Colors.green,
        onConfirmColor: Colors.yellow,
      ),
    );

    expect(tester.renderedStyleOf('Title').color, Colors.purple);
    expect(tester.renderedStyleOf('Content').color, Colors.orange);
    expect(tester.renderedStyleOf('Cancel').color, Colors.green);
    expect(tester.renderedStyleOf('Confirm').color, Colors.yellow);
  });
}
