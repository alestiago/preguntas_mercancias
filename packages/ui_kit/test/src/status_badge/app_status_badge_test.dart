import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('colors its child over a muted circle', (tester) async {
    await tester.pumpUiKit(
      const Center(
        child: AppStatusBadge(
          style: AppStatusBadgeStyle(color: Colors.purple),
          child: Icon(Icons.check),
        ),
      ),
    );

    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.check)));
    expect(iconTheme.color, Colors.purple);
    expect(iconTheme.size, 20);
    final circle = tester.widget<Container>(
      find.ancestor(
        of: find.byIcon(Icons.check),
        matching: find.byType(Container),
      ),
    );
    expect(
      (circle.decoration! as BoxDecoration).color,
      testTheme.colors.surfaceMuted,
    );
    expect(tester.getSize(find.byType(AppStatusBadge)), const Size.square(38));
  });

  testWidgets('reads its semantic label instead of its child', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const AppStatusBadge(semanticLabel: 'Correct', child: Text('C')),
    );

    expect(find.bySemanticsLabel('Correct'), findsOneWidget);
    expect(find.bySemanticsLabel('C'), findsNothing);
    semantics.dispose();
  });
}
