import 'package:drift/drift.dart';

import 'fts5_marked.dart';

/// FTS5's auxiliary functions on a Drift virtual table, as SQL to put in a
/// query, naming columns by their generated getter instead of their index.
///
/// The markers are SQL constants, so the fragments bind no variables and the
/// `?` of a query are only the values it chooses. Read what they return with
/// `Fts5QueryRow.readMarked`.
extension Fts5Functions on VirtualTableInfo<Table, Object?> {
  /// `highlight()`: the whole value of [column], with its matches marked.
  String highlight(GeneratedColumn<Object> column) {
    return 'highlight($actualTableName, ${_indexOf(column)}, '
        '$_start, $_end)';
  }

  /// `snippet()`: the part of [column] around its matches, at most [words]
  /// long, with its matches marked and `…` where it was cut.
  String snippet(GeneratedColumn<Object> column, {required int words}) {
    return 'snippet($actualTableName, ${_indexOf(column)}, '
        "$_start, $_end, '…', $words)";
  }

  /// `bm25()` with a weight per column. Columns not in [weights] weigh 0, so
  /// a match in them doesn't affect the rank.
  String bm25(Map<GeneratedColumn<Object>, double> weights) {
    for (final column in weights.keys) {
      _indexOf(column);
    }
    final perColumn = [for (final column in $columns) weights[column] ?? 0.0];
    return 'bm25($actualTableName, ${perColumn.join(', ')})';
  }

  /// The FTS5 index of [column]: its position in `CREATE VIRTUAL TABLE`,
  /// which is the order Drift generates [$columns] in.
  int _indexOf(GeneratedColumn<Object> column) {
    final index = $columns.indexOf(column);
    if (index < 0) {
      throw ArgumentError.value(
        column.name,
        'column',
        'Not a column of $actualTableName',
      );
    }
    return index;
  }
}

/// [Fts5Marked.start] and [Fts5Marked.end] as SQL expressions.
final _start = 'char(${Fts5Marked.start.codeUnitAt(0)})';
final _end = 'char(${Fts5Marked.end.codeUnitAt(0)})';
