import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('draws the current step as a wider pill', (tester) async {
    await tester.pumpUiKit(
      const Center(child: AppStepIndicator(count: 4, current: 1)),
    );

    final dots = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .toList();
    expect(dots, hasLength(4));
    final widths = [
      for (final dot in dots) tester.getSize(find.byWidget(dot)).width,
    ];
    expect(widths, [6, 22, 6, 6]);
    expect(
      (dots[1].decoration! as BoxDecoration).color,
      testTheme.colors.accent,
    );
    expect(
      (dots[0].decoration! as BoxDecoration).color,
      testTheme.colors.track,
    );
  });

  testWidgets('reads its semantic label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const Center(
        child: AppStepIndicator(
          count: 4,
          current: 0,
          semanticLabel: 'Paso 1 de 4',
        ),
      ),
    );

    expect(find.bySemanticsLabel('Paso 1 de 4'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const Center(
        child: AppStepIndicator(
          count: 2,
          current: 0,
          style: AppStepIndicatorStyle(currentColor: Colors.purple),
        ),
      ),
    );

    final current = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .first;
    expect((current.decoration! as BoxDecoration).color, Colors.purple);
  });
}
