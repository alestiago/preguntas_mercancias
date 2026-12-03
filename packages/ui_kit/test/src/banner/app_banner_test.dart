import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its slots', (tester) async {
    await tester.pumpUiKit(
      const AppBanner(icon: Icon(Icons.info), child: Text('Message')),
    );

    final style = tester.renderedStyleOf('Message');
    expect(style.color, testTheme.colors.onSecondaryContainer);
    expect(style.fontWeight, FontWeight.w600);
    expect(tester.getSize(find.byType(Icon)), const Size.square(22));
    expect(
      IconTheme.of(tester.element(find.byType(Icon))).color,
      testTheme.colors.onSecondaryContainer,
    );
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppBanner(
        icon: Icon(Icons.check_circle),
        style: AppBannerStyle(
          iconColor: Colors.green,
          textStyle: TextStyle(color: Colors.green),
        ),
        child: Text('Message'),
      ),
    );

    final style = tester.renderedStyleOf('Message');
    expect(style.color, Colors.green);
    expect(style.fontWeight, FontWeight.w600);
    expect(IconTheme.of(tester.element(find.byType(Icon))).color, Colors.green);
  });

  testWidgets('shows an optional action', (tester) async {
    var actionCount = 0;
    await tester.pumpUiKit(
      AppBanner(
        icon: const Icon(Icons.error),
        action: TextButton(
          onPressed: () => actionCount += 1,
          child: const Text('Retry'),
        ),
        child: const Text('Message'),
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(actionCount, 1);
  });

  testWidgets('wraps a long message instead of overflowing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpUiKit(
      AppBanner(
        icon: const Icon(Icons.error),
        action: TextButton(onPressed: () {}, child: const Text('Retry')),
        child: Text('A long message that does not fit on one line. ' * 3),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('is announced when it appears', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const AppBanner(icon: Icon(Icons.info), child: Text('Message')),
    );

    expect(
      tester.getSemantics(find.byType(AppBanner)),
      matchesSemantics(isLiveRegion: true, label: 'Message'),
    );
    semantics.dispose();
  });

  testWidgets('reads its semantic label instead of its message, '
      'and keeps its action', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      AppBanner(
        icon: const Icon(Icons.check_circle),
        semanticLabel: 'Correct. Answer C',
        action: TextButton(onPressed: () {}, child: const Text('Retry')),
        child: const Text('✓ C'),
      ),
    );

    expect(find.bySemanticsLabel('Correct. Answer C'), findsOneWidget);
    expect(find.bySemanticsLabel('✓ C'), findsNothing);
    expect(find.bySemanticsLabel('Retry'), findsOneWidget);
    semantics.dispose();
  });
}
