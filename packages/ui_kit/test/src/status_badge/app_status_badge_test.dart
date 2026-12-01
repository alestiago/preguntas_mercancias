import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('tints its child and background', (tester) async {
    await tester.pumpUiKit(
      const AppStatusBadge(
        style: AppStatusBadgeStyle(color: Colors.purple),
        child: Icon(Icons.check),
      ),
    );

    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.foregroundColor, Colors.purple);
    expect(avatar.backgroundColor, Colors.purple.withValues(alpha: 0.12));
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
