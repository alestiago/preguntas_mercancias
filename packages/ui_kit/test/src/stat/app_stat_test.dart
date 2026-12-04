import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('styles its label and value', (tester) async {
    await tester.pumpUiKit(
      const AppStat(label: Text('Dominadas'), value: Text('248')),
    );

    expect(
      tester.renderedStyleOf('Dominadas').color,
      testTheme.colors.onSurfaceMuted,
    );
    expect(tester.renderedStyleOf('248').fontWeight, FontWeight.w600);
  });

  testWidgets('shows a dot in its marker color', (tester) async {
    await tester.pumpUiKit(
      const AppStat(
        label: Text('Por repasar'),
        value: Text('31'),
        markerColor: Colors.orange,
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            (widget.decoration as BoxDecoration?)?.color == Colors.orange,
      ),
      findsOneWidget,
    );
  });

  testWidgets('is read as one item', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      const AppStat(label: Text('Dominadas'), value: Text('248')),
    );

    expect(find.bySemanticsLabel('Dominadas\n248'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the card style draws an outline', (tester) async {
    late AppStatStyle card;
    await tester.pumpUiKit(
      Builder(
        builder: (context) {
          card = AppStatStyle.card(context);
          return AppStat(
            style: card,
            label: const Text('Correctas'),
            value: const Text('34'),
          );
        },
      ),
    );

    expect(card.side!.color, testTheme.colors.outline);
    expect(tester.renderedStyleOf('34').fontSize, 24);
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppStat(
        label: Text('Dominadas'),
        value: Text('248'),
        style: AppStatStyle(valueTextStyle: TextStyle(color: Colors.purple)),
      ),
    );

    final style = tester.renderedStyleOf('248');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, FontWeight.w600);
  });
}
