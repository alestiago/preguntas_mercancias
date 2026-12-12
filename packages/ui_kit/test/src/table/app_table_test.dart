import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

AppTable _plans({int? highlightedColumn = 2, AppTableStyle? style}) {
  return AppTable(
    highlightedColumn: highlightedColumn,
    style: style,
    columns: const [
      AppTableColumn(flex: 2),
      AppTableColumn(header: Text('Free')),
      AppTableColumn(header: Text('Pro')),
    ],
    rows: const [
      AppTableRow(cells: [Text('Exams'), Text('3'), Text('Unlimited')]),
      AppTableRow(cells: [Text('Search'), Text('First 3'), Icon(Icons.check)]),
    ],
  );
}

Color? _backgroundOf(WidgetTester tester, String text) {
  final box = tester.widget<ColoredBox>(
    find.ancestor(of: find.text(text), matching: find.byType(ColoredBox)).first,
  );
  return box.color;
}

void main() {
  testWidgets('styles the header, row names and cells', (tester) async {
    await tester.pumpUiKit(_plans(highlightedColumn: null));

    final colors = testTheme.colors;
    expect(tester.renderedStyleOf('Free').color, colors.onSurfaceMuted);
    expect(tester.renderedStyleOf('Exams').color, colors.onSurface);
    expect(tester.renderedStyleOf('Exams').fontWeight, FontWeight.w500);
    expect(tester.renderedStyleOf('3').color, colors.onSurfaceMuted);
    expect(_backgroundOf(tester, 'Free'), colors.surfaceMuted);
  });

  testWidgets('highlights a column, header and cells', (tester) async {
    await tester.pumpUiKit(_plans());

    final colors = testTheme.colors;
    expect(tester.renderedStyleOf('Pro').color, colors.onAccent);
    expect(_backgroundOf(tester, 'Pro'), colors.accent);
    expect(tester.renderedStyleOf('Unlimited').color, colors.onAccentContainer);
    expect(_backgroundOf(tester, 'Unlimited'), colors.accentContainer);

    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.check)));
    expect(iconTheme.color, colors.onAccentContainer);
    expect(iconTheme.size, 20);
  });

  testWidgets('a highlighted cell is as tall as its row', (tester) async {
    await tester.pumpUiKit(
      SizedBox(
        width: 240,
        child: AppTable(
          highlightedColumn: 1,
          columns: const [AppTableColumn(), AppTableColumn()],
          rows: const [
            AppTableRow(
              cells: [
                Text('A name long enough to wrap onto several lines'),
                Text('Yes'),
              ],
            ),
          ],
        ),
      ),
    );

    final rowName = tester.getSize(
      find
          .ancestor(
            of: find.textContaining('A name'),
            matching: find.byType(Padding),
          )
          .first,
    );
    final highlighted = tester.getSize(
      find
          .ancestor(of: find.text('Yes'), matching: find.byType(ColoredBox))
          .first,
    );
    expect(highlighted.height, rowName.height);
  });

  testWidgets('a column is never narrower than its longest word', (
    tester,
  ) async {
    await tester.pumpUiKit(
      Center(
        child: SizedBox(
          width: 300,
          child: AppTable(
            columns: const [AppTableColumn(flex: 4), AppTableColumn()],
            rows: const [
              AppTableRow(cells: [Text('A row name'), Text('Unlimited')]),
            ],
          ),
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.text('Unlimited'),
    );
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(paragraph.getMinIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('never overflows, even when the words can\'t fit', (
    tester,
  ) async {
    await tester.pumpUiKit(
      Center(
        child: SizedBox(
          width: 120,
          child: AppTable(
            columns: const [AppTableColumn(), AppTableColumn()],
            rows: const [
              AppTableRow(cells: [Text('Extraordinarily'), Text('Unlimited')]),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getTopRight(find.text('Unlimited')).dx,
      lessThanOrEqualTo(tester.getTopRight(find.byType(Table)).dx),
    );
  });

  testWidgets('has no header row when no column has a header', (tester) async {
    await tester.pumpUiKit(
      AppTable(
        columns: const [
          AppTableColumn(),
          AppTableColumn(alignment: AppTableCellAlignment.end),
        ],
        rows: const [
          AppTableRow(cells: [Text('Total'), Text('7,99 €')]),
        ],
      ),
    );

    final table = tester.widget<Table>(find.byType(Table));
    expect(table.children, hasLength(1));
    expect(
      tester
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.text('7,99 €'),
                  matching: find.byType(DefaultTextStyle),
                )
                .first,
          )
          .textAlign,
      TextAlign.end,
    );
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      _plans(
        style: const AppTableStyle(
          highlightedCellTextStyle: TextStyle(color: Colors.purple),
          highlightedCellBackgroundColor: Colors.amber,
        ),
      ),
    );

    final style = tester.renderedStyleOf('Unlimited');
    expect(style.color, Colors.purple);
    expect(style.fontWeight, FontWeight.w600);
    expect(_backgroundOf(tester, 'Unlimited'), Colors.amber);
  });

  test('every row has one cell per column', () {
    expect(
      () => AppTable(
        columns: const [AppTableColumn(), AppTableColumn()],
        rows: const [
          AppTableRow(cells: [Text('Only one')]),
        ],
      ),
      throwsAssertionError,
    );
  });
}
