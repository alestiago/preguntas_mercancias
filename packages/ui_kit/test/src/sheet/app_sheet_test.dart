import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  testWidgets('shows its content and completes with its value', (tester) async {
    int? result;
    await tester.pumpUiKit(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await AppSheet.show<int>(
              context,
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).pop(13),
                child: const Text('Pregunta 13'),
              ),
            );
          },
          child: const Text('Abrir'),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(AppSheet), findsOneWidget);

    await tester.tap(find.text('Pregunta 13'));
    await tester.pumpAndSettle();
    expect(result, 13);
    expect(find.byType(AppSheet), findsNothing);
  });

  testWidgets('rounds its top corners', (tester) async {
    await tester.pumpUiKit(const AppSheet(child: Text('Contenido')));

    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(AppSheet),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, testTheme.colors.surface);
    expect(
      decoration.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(AppLayout.sheetRadius)),
    );
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      const AppSheet(
        style: AppSheetStyle(backgroundColor: Colors.purple),
        child: Text('Contenido'),
      ),
    );

    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(AppSheet),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).color, Colors.purple);
  });

  testWidgets('has no outline unless its style gives one', (tester) async {
    BoxDecoration decorationOf(WidgetTester tester) =>
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(AppSheet),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;

    await tester.pumpUiKit(const AppSheet(child: Text('Contenido')));
    expect(decorationOf(tester).border, isNull);

    await tester.pumpUiKit(
      const AppSheet(
        style: AppSheetStyle(side: BorderSide(color: Colors.amber)),
        child: Text('Contenido'),
      ),
    );
    expect(
      decorationOf(tester).border,
      Border.fromBorderSide(const BorderSide(color: Colors.amber)),
    );
  });
}
