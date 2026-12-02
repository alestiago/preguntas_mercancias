import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its slots', (tester) async {
    await tester.pumpUiKit(
      const AppMessagePanel(icon: Icon(Icons.error), message: Text('Message')),
    );

    final style = tester.renderedStyleOf('Message');
    final expected = Theme.of(tester.element(find.text('Message')))
        .textTheme
        .titleMedium!;
    expect(style.fontSize, expected.fontSize);
    expect(style.fontWeight, expected.fontWeight);
    expect(tester.getSize(find.byType(Icon)), const Size.square(42));
    expect(
      IconTheme.of(tester.element(find.byType(Icon))).color,
      testTheme.colors.onSurfaceVariant,
    );
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppMessagePanel(
        icon: Icon(Icons.error),
        message: Text('Message'),
        style: AppMessagePanelStyle(
          iconColor: Colors.purple,
          messageTextStyle: TextStyle(color: Colors.orange),
        ),
      ),
    );

    final style = tester.renderedStyleOf('Message');
    final expected = Theme.of(tester.element(find.text('Message')))
        .textTheme
        .titleMedium!;
    expect(style.color, Colors.orange);
    expect(style.fontSize, expected.fontSize);
    expect(
      IconTheme.of(tester.element(find.byType(Icon))).color,
      Colors.purple,
    );
  });

  testWidgets('shows an optional action', (tester) async {
    var actionCount = 0;
    await tester.pumpUiKit(
      AppMessagePanel(
        icon: const Icon(Icons.error),
        message: const Text('Message'),
        action: TextButton(
          onPressed: () => actionCount += 1,
          child: const Text('Retry'),
        ),
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(actionCount, 1);
  });
}
