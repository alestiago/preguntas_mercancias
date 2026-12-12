import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A small table of rows that share columns, such as a comparison of plans
/// by feature or the lines of a receipt.
///
/// The first column names each row. One column may be highlighted, such as
/// the plan being offered. Cells are widgets: a `Text`, or an `Icon`, which
/// takes the cell's text color. Every row has one cell per column.
///
/// The cells of a row share its height, so a highlighted column is one
/// unbroken band. For long lists, use rows of a list instead: a table lays
/// out every cell at once.
class AppTable extends StatelessWidget {
  AppTable({
    super.key,
    required this.columns,
    required this.rows,
    this.highlightedColumn,
    this.style,
  }) : assert(columns.isNotEmpty, 'A table has at least one column.'),
       assert(
         rows.every((row) => row.cells.length == columns.length),
         'Every row has one cell per column.',
       ),
       assert(
         highlightedColumn == null ||
             (highlightedColumn >= 0 && highlightedColumn < columns.length),
         'The highlighted column is one of the columns.',
       );

  final List<AppTableColumn> columns;
  final List<AppTableRow> rows;

  /// The index of the column to highlight, if any.
  final int? highlightedColumn;

  final AppTableStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppTableStyle.of(context).merge(this.style);
    final borderRadius = style.borderRadius!;
    final hasHeader = columns.any((column) => column.header != null);

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(
          color: style.borderColor!,
          width: AppLayout.hairline,
        ),
        borderRadius: borderRadius,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: ColoredBox(
          color: style.backgroundColor!,
          child: Table(
            columnWidths: {
              for (final (index, column) in columns.indexed)
                index: _AppTableColumnWidth(column.flex),
            },
            defaultVerticalAlignment:
                TableCellVerticalAlignment.intrinsicHeight,
            border: TableBorder(
              horizontalInside: BorderSide(
                color: style.dividerColor!,
                width: AppLayout.hairline,
              ),
            ),
            children: [
              if (hasHeader)
                TableRow(
                  children: [
                    for (final (index, column) in columns.indexed)
                      _headerCell(index, column, style),
                  ],
                ),
              for (final row in rows)
                TableRow(
                  children: [
                    for (final (index, cell) in row.cells.indexed)
                      _bodyCell(index, cell, style),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerCell(int index, AppTableColumn column, AppTableStyle style) {
    final highlighted = index == highlightedColumn;
    return _AppTableCell(
      alignment: _alignmentOf(index),
      padding: style.cellPadding!,
      iconSize: style.iconSize,
      backgroundColor: highlighted
          ? style.highlightedHeaderBackgroundColor
          : style.headerBackgroundColor,
      textStyle: highlighted
          ? style.highlightedHeaderTextStyle
          : style.headerTextStyle,
      child: column.header ?? const SizedBox.shrink(),
    );
  }

  Widget _bodyCell(int index, Widget cell, AppTableStyle style) {
    final highlighted = index == highlightedColumn;
    return _AppTableCell(
      alignment: _alignmentOf(index),
      padding: style.cellPadding!,
      iconSize: style.iconSize,
      backgroundColor: highlighted
          ? style.highlightedCellBackgroundColor
          : null,
      textStyle: switch ((highlighted, index)) {
        (true, _) => style.highlightedCellTextStyle,
        (false, 0) => style.rowHeaderTextStyle,
        (false, _) => style.cellTextStyle,
      },
      child: cell,
    );
  }

  AppTableCellAlignment _alignmentOf(int index) =>
      columns[index].alignment ??
      (index == 0 ? AppTableCellAlignment.start : AppTableCellAlignment.center);
}

/// A flexible column that is never narrower than its longest word, so text
/// wraps between words.
///
/// When the longest words of all the columns can't fit side by side, as with
/// very large text, every column's minimum shrinks by the same ratio: the
/// table never overflows, and words break as little as possible.
class _AppTableColumnWidth extends TableColumnWidth {
  const _AppTableColumnWidth(this.flexValue);

  final double flexValue;

  static const _content = IntrinsicColumnWidth();

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) {
    final longestWord = _content.minIntrinsicWidth(cells, containerWidth);
    if (cells.isEmpty || !containerWidth.isFinite) {
      return longestWord;
    }
    // Cells are children of the table, which knows the other columns.
    final table = cells.first.parent! as RenderTable;
    var allLongestWords = 0.0;
    for (var x = 0; x < table.columns; x += 1) {
      allLongestWords += _content.minIntrinsicWidth(
        table.column(x),
        containerWidth,
      );
    }
    if (allLongestWords <= containerWidth) {
      return longestWord;
    }
    return longestWord * containerWidth / allLongestWords;
  }

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) {
    return _content.maxIntrinsicWidth(cells, containerWidth);
  }

  @override
  double? flex(Iterable<RenderBox> cells) => flexValue;
}

class _AppTableCell extends StatelessWidget {
  const _AppTableCell({
    required this.alignment,
    required this.padding,
    required this.iconSize,
    required this.backgroundColor,
    required this.textStyle,
    required this.child,
  });

  final AppTableCellAlignment alignment;
  final EdgeInsetsGeometry padding;
  final double? iconSize;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget cell = Padding(
      padding: padding,
      child: Align(
        alignment: alignment._alignment,
        widthFactor: 1,
        child: IconTheme.merge(
          data: IconThemeData(size: iconSize, color: textStyle?.color),
          child: DefaultTextStyle.merge(
            style: textStyle,
            textAlign: alignment._textAlign,
            child: child,
          ),
        ),
      ),
    );
    if (backgroundColor case final color?) {
      cell = ColoredBox(color: color, child: cell);
    }
    return cell;
  }
}

@immutable
class AppTableStyle {
  const AppTableStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.dividerColor,
    this.cellPadding,
    this.iconSize,
    this.headerBackgroundColor,
    this.headerTextStyle,
    this.highlightedHeaderBackgroundColor,
    this.highlightedHeaderTextStyle,
    this.rowHeaderTextStyle,
    this.cellTextStyle,
    this.highlightedCellBackgroundColor,
    this.highlightedCellTextStyle,
  });

  /// The style that the theme gives to every [AppTable].
  static AppTableStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).tableStyle);
  }

  static AppTableStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final typography = theme.typography;
    return AppTableStyle(
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      dividerColor: colors.outline,
      cellPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space12,
      ),
      iconSize: 20,
      headerBackgroundColor: colors.surfaceMuted,
      headerTextStyle: typography.label.copyWith(
        color: colors.onSurfaceMuted,
        fontWeight: FontWeight.w600,
      ),
      highlightedHeaderBackgroundColor: colors.accent,
      highlightedHeaderTextStyle: typography.label.copyWith(
        color: colors.onAccent,
        fontWeight: FontWeight.w600,
      ),
      rowHeaderTextStyle: typography.body.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w500,
      ),
      cellTextStyle: typography.body.copyWith(color: colors.onSurfaceMuted),
      highlightedCellBackgroundColor: colors.accentContainer,
      highlightedCellTextStyle: typography.body.copyWith(
        color: colors.onAccentContainer,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;

  /// The lines between rows, and under the header.
  final Color? dividerColor;
  final EdgeInsetsGeometry? cellPadding;

  /// The size of icons in cells. Their color is the cell's text color.
  final double? iconSize;

  final Color? headerBackgroundColor;
  final TextStyle? headerTextStyle;
  final Color? highlightedHeaderBackgroundColor;
  final TextStyle? highlightedHeaderTextStyle;

  /// The text of the first column, which names each row.
  final TextStyle? rowHeaderTextStyle;

  /// The text of the other cells.
  final TextStyle? cellTextStyle;
  final Color? highlightedCellBackgroundColor;
  final TextStyle? highlightedCellTextStyle;

  AppTableStyle merge(AppTableStyle? other) {
    return AppTableStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      borderColor: other?.borderColor ?? borderColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      dividerColor: other?.dividerColor ?? dividerColor,
      cellPadding: other?.cellPadding ?? cellPadding,
      iconSize: other?.iconSize ?? iconSize,
      headerBackgroundColor:
          other?.headerBackgroundColor ?? headerBackgroundColor,
      headerTextStyle: _mergeText(headerTextStyle, other?.headerTextStyle),
      highlightedHeaderBackgroundColor:
          other?.highlightedHeaderBackgroundColor ??
          highlightedHeaderBackgroundColor,
      highlightedHeaderTextStyle: _mergeText(
        highlightedHeaderTextStyle,
        other?.highlightedHeaderTextStyle,
      ),
      rowHeaderTextStyle: _mergeText(
        rowHeaderTextStyle,
        other?.rowHeaderTextStyle,
      ),
      cellTextStyle: _mergeText(cellTextStyle, other?.cellTextStyle),
      highlightedCellBackgroundColor:
          other?.highlightedCellBackgroundColor ??
          highlightedCellBackgroundColor,
      highlightedCellTextStyle: _mergeText(
        highlightedCellTextStyle,
        other?.highlightedCellTextStyle,
      ),
    );
  }

  static TextStyle? _mergeText(TextStyle? base, TextStyle? other) =>
      base?.merge(other) ?? other;
}

/// A column of an [AppTable].
@immutable
class AppTableColumn {
  const AppTableColumn({this.header, this.flex = 1, this.alignment});

  /// The column's name in the header row, such as a plan's. The table shows
  /// a header row when any column has one.
  final Widget? header;

  /// The column's share of the width the cells leave free, against the other
  /// columns'. A column is never narrower than its longest word, unless the
  /// longest words of all the columns can't fit side by side.
  final double flex;

  /// Where cells sit across the column. Null puts the first column at the
  /// start and the others in the center.
  final AppTableCellAlignment? alignment;
}

/// A row of an [AppTable]: one cell per column, the first naming the row.
@immutable
class AppTableRow {
  const AppTableRow({required this.cells});

  final List<Widget> cells;
}

/// Where the cells of a column sit, and how their text lines up.
enum AppTableCellAlignment {
  start(AlignmentDirectional.centerStart, TextAlign.start),
  center(Alignment.center, TextAlign.center),
  end(AlignmentDirectional.centerEnd, TextAlign.end);

  const AppTableCellAlignment(this._alignment, this._textAlign);

  final AlignmentGeometry _alignment;
  final TextAlign _textAlign;
}
