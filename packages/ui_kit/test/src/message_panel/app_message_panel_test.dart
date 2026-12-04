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
    expect(style.fontSize, testTheme.typography.body.fontSize);
    expect(style.color, testTheme.colors.onSurfaceMuted);
    expect(tester.getSize(find.byType(Icon)), const Size.square(28));
    expect(
      IconTheme.of(tester.element(find.byType(Icon))).color,
      testTheme.colors.onSurfaceMuted,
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
    expect(style.color, Colors.orange);
    expect(style.fontSize, testTheme.typography.body.fontSize);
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

  testWidgets('styles an optional title', (tester) async {
    await tester.pumpUiKit(
      const AppMessagePanel(
        icon: Icon(Icons.error),
        title: Text('Title'),
        message: Text('Message'),
      ),
    );

    final style = tester.renderedStyleOf('Title');
    expect(style.fontSize, testTheme.typography.heading.fontSize);
    expect(style.color, testTheme.colors.onSurface);
  });

  testWidgets('shows an illustration instead of the icon', (tester) async {
    await tester.pumpUiKit(
      const AppMessagePanel(
        icon: Icon(Icons.error),
        illustration: SizedBox(key: Key('art'), width: 400, height: 400),
        message: Text('Message'),
      ),
    );

    expect(find.byIcon(Icons.error), findsNothing);
    expect(tester.getSize(find.byKey(const Key('art'))).height, 150);
  });
}
