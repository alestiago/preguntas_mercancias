import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  BoxDecoration decorationOf(WidgetTester tester) {
    return tester
            .widget<DecoratedBox>(
              find.descendant(
                of: find.byType(AppSurface),
                matching: find.byType(DecoratedBox),
              ),
            )
            .decoration
        as BoxDecoration;
  }

  testWidgets('outlines and pads its child by default', (tester) async {
    await tester.pumpUiKit(
      const Center(child: AppSurface(child: SizedBox.square(dimension: 10))),
    );

    final decoration = decorationOf(tester);
    expect(decoration.color, testTheme.colorScheme.surface);
    expect(
      decoration.border,
      Border.all(color: testTheme.colorScheme.outlineVariant),
    );
    expect(tester.getSize(find.byType(AppSurface)), const Size.square(42));
  });

  testWidgets('applies its style', (tester) async {
    await tester.pumpUiKit(
      const Center(
        child: AppSurface(
          style: AppSurfaceStyle(
            color: Colors.purple,
            side: BorderSide.none,
            padding: EdgeInsets.zero,
          ),
          child: SizedBox.square(dimension: 10),
        ),
      ),
    );

    expect(decorationOf(tester).color, Colors.purple);
    expect(
      decorationOf(tester).border,
      const Border.fromBorderSide(BorderSide.none),
    );
    expect(tester.getSize(find.byType(AppSurface)), const Size.square(10));
  });
}
