import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../support/use_case_frame.dart';

final appTableComponent = WidgetbookComponent(
  name: 'AppTable',
  useCases: [
    WidgetbookUseCase(
      name: 'Default',
      builder: (context) {
        final highlighted = context.knobs.int.slider(
          label: 'Highlighted column (0 = none)',
          initialValue: 2,
          max: 2,
        );
        return UseCaseFrame(
          builder: (_) => _PlansTable(
            highlightedColumn: highlighted == 0 ? null : highlighted,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Without header',
      builder: (context) {
        return UseCaseFrame(
          builder: (_) => AppTable(
            columns: const [
              AppTableColumn(flex: 2),
              AppTableColumn(alignment: AppTableCellAlignment.end),
            ],
            rows: const [
              AppTableRow(cells: [Text('Premium, pago único'), Text('9,99 €')]),
              AppTableRow(
                cells: [
                  Text('Descuento Autoescuela Pepe (20 %)'),
                  Text('−2,00 €'),
                ],
              ),
              AppTableRow(cells: [Text('Total'), Text('7,99 €')]),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Styled',
      builder: (context) {
        final style = AppTableStyle(
          borderColor: context.knobs.color(
            label: 'Style: border color',
            initialValue: Colors.indigo,
          ),
          highlightedHeaderBackgroundColor: context.knobs.color(
            label: 'Style: highlighted header background',
            initialValue: Colors.indigo,
          ),
          highlightedCellBackgroundColor: context.knobs.color(
            label: 'Style: highlighted cell background',
            initialValue: Colors.indigo.shade50,
          ),
          highlightedCellTextStyle: TextStyle(
            color: context.knobs.color(
              label: 'Style: highlighted cell text color',
              initialValue: Colors.indigo.shade900,
            ),
          ),
        );
        return UseCaseFrame(
          builder: (_) => _PlansTable(highlightedColumn: 2, style: style),
        );
      },
    ),
  ],
);

/// A comparison of two plans by feature, with sample data.
class _PlansTable extends StatelessWidget {
  const _PlansTable({required this.highlightedColumn, this.style});

  final int? highlightedColumn;
  final AppTableStyle? style;

  @override
  Widget build(BuildContext context) {
    return AppTable(
      highlightedColumn: highlightedColumn,
      style: style,
      columns: const [
        AppTableColumn(flex: 1.7),
        AppTableColumn(header: Text('Gratis')),
        AppTableColumn(header: Text('Premium')),
      ],
      rows: const [
        AppTableRow(cells: [Text('Simulacros'), Text('3'), Text('Ilimitados')]),
        AppTableRow(
          cells: [
            Text('Tus propias plantillas'),
            Icon(Icons.remove, semanticLabel: 'No'),
            Icon(Icons.check, semanticLabel: 'Sí'),
          ],
        ),
        AppTableRow(
          cells: [
            Text('Resultados al buscar'),
            Text('Los 3 primeros'),
            Text('Todos'),
          ],
        ),
        AppTableRow(
          cells: [
            Text('Práctica y repaso de fallos'),
            Icon(Icons.check, semanticLabel: 'Sí'),
            Icon(Icons.check, semanticLabel: 'Sí'),
          ],
        ),
      ],
    );
  }
}
