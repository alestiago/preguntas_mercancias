import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('uses title typography and omits the optional line', (
    tester,
  ) async {
    await tester.pumpUiKit(const AppPageHeader(title: Text('Cuenta')));
    expect(
      tester.renderedStyleOf('Cuenta').fontSize,
      testTheme.typography.title.fontSize,
    );
    expect(find.byType(Icon), findsNothing);
  });
  testWidgets('wraps the badge and email at narrow widths', (tester) async {
    await tester.pumpUiKit(
      const SizedBox(
        width: 220,
        child: AppPageHeader(
          title: Text('Lucía Fernández Gómez'),
          badge: AppPill(child: Text('Premium')),
          subtitleLeading: Icon(Icons.mail_outline),
          subtitle: Text('lucia.fernandez@example.com'),
          style: AppPageHeaderStyle(
            subtitleTextStyle: TextStyle(color: Colors.purple),
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.byType(AppPill)).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text('Lucía Fernández Gómez')).dy,
      ),
    );
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.mail_outline))).color,
      Colors.purple,
    );
    expect(
      tester.renderedStyleOf('lucia.fernandez@example.com').color,
      Colors.purple,
    );
    expect(tester.takeException(), isNull);
  });
}
