import 'package:drift/drift.dart';

import 'fts5_match.dart';
import '../search_query.dart';
import '../search_results.dart';

/// How the FTS5 searches read a [SearchQuery]: what to match, and which page.
///
/// An extension, not a member, so the public [SearchQuery] stays free of the
/// SQLite implementation.
extension Fts5SearchQuery on SearchQuery {
  /// What to match, or null when the query should find nothing.
  Fts5Match? get fts5Match => Fts5Match.of(text);

  /// The values of `LIMIT ? OFFSET ?`: one more row than a page holds, to know
  /// whether there is a next page.
  List<Variable<int>> get pageVariables => [
    Variable(limit + 1),
    Variable(offset),
  ];

  /// The page of hits in [rows], selected with [pageVariables].
  SearchResults<Hit> pageOf<Hit>(
    List<QueryRow> rows,
    Hit Function(QueryRow row) hitOf,
  ) {
    return SearchResults(
      hits: rows.take(limit).map(hitOf),
      hasMore: rows.length > limit,
    );
  }
}
