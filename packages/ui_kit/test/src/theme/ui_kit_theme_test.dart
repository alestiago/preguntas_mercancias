import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  const pill = AppPill(child: Text('pill'));
  const purplePill = AppPillStyle(textStyle: TextStyle(color: Colors.purple));

  testWidgets('component defaults come from its colors', (tester) async {
    await tester.pumpUiKit(
      pill,
      theme: UiKitThemeData(
        colors: testTheme.colors.copyWith(onPrimaryContainer: Colors.orange),
      ),
    );

    expect(tester.renderedStyleOf('pill').color, Colors.orange);
  });

  testWidgets('its component style wins over the defaults', (tester) async {
    await tester.pumpUiKit(
      pill,
      theme: UiKitThemeData(colors: testTheme.colors, pillStyle: purplePill),
    );

    expect(tester.renderedStyleOf('pill').color, Colors.purple);
    expect(
      tester.renderedStyleOf('pill').fontWeight,
      AppTypography.strongWeight,
    );
  });

  testWidgets("a component's own style wins over it", (tester) async {
    await tester.pumpUiKit(
      const AppPill(
        style: AppPillStyle(textStyle: TextStyle(color: Colors.green)),
        child: Text('pill'),
      ),
      theme: UiKitThemeData(colors: testTheme.colors, pillStyle: purplePill),
    );

    expect(tester.renderedStyleOf('pill').color, Colors.green);
  });

  testWidgets('Material widgets follow its colors', (tester) async {
    late ColorScheme scheme;
    await tester.pumpUiKit(
      Builder(
        builder: (context) {
          scheme = Theme.of(context).colorScheme;
          return const SizedBox();
        },
      ),
      theme: UiKitThemeData(
        colors: testTheme.colors.copyWith(primary: Colors.orange),
      ),
    );

    expect(scheme.primary, Colors.orange);
    expect(scheme.error, testTheme.colors.incorrect);
  });

  testWidgets('a nested theme replaces the outer one', (tester) async {
    await tester.pumpUiKit(
      UiKitTheme(
        data: UiKitThemeData(colors: testTheme.colors, pillStyle: purplePill),
        child: pill,
      ),
    );

    expect(tester.renderedStyleOf('pill').color, Colors.purple);
  });

  testWidgets('explains when it is missing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: pill));

    expect(
      tester.takeException(),
      isFlutterError.having(
        (error) => error.message,
        'message',
        contains('No UiKitTheme found'),
      ),
    );
  });
}
