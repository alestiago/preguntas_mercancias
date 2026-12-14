import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

void main() {
  testWidgets('tapOutsideModal closes a bottom sheet', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) =>
                    const SizedBox(height: 200, child: Text('Hoja')),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Hoja'), findsOne);

    await tester.tapOutsideModal();

    expect(find.text('Hoja'), findsNothing);
  });
}
