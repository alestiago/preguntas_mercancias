import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

Finder dividers() => find.byWidgetPredicate(
  (widget) => widget is ColoredBox && widget.color == testTheme.colors.outline,
);

void main() {
  testWidgets('draws a hairline between rows', (tester) async {
    await tester.pumpUiKit(
      const AppListSection(
        dividerIndent: 52,
        children: [
          AppListRow(title: Text('A')),
          AppListRow(title: Text('B')),
          AppListRow(title: Text('C')),
        ],
      ),
    );

    expect(dividers(), findsNWidgets(2));
    expect(tester.getTopLeft(dividers().first).dx, 52);
    expect(tester.getSize(dividers().first).height, AppLayout.hairline);
  });

  testWidgets('styles its label as a header', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const AppListSection(
        label: Text('Estudio'),
        children: [AppListRow(title: Text('A'))],
      ),
    );

    expect(
      tester.renderedStyleOf('Estudio').color,
      testTheme.colors.onSurfaceMuted,
    );
    expect(
      tester.getSemantics(find.text('Estudio')),
      matchesSemantics(isHeader: true, label: 'Estudio'),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppListSection(
        label: Text('Estudio'),
        style: AppListSectionStyle(
          labelTextStyle: TextStyle(color: Colors.purple),
        ),
        children: [AppListRow(title: Text('A'))],
      ),
    );

    expect(tester.renderedStyleOf('Estudio').color, Colors.purple);
  });
}
