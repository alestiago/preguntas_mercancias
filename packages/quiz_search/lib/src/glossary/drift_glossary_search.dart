import 'package:drift/drift.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../core/fts5/fts5_functions.dart';
import '../core/fts5/fts5_marked.dart';
import '../core/fts5/fts5_search_query.dart';
import '../core/indexing_guard.dart';
import '../core/search_results.dart';
import '../database/search_database.dart';
import 'glossary_search.dart';
import 'glossary_search_hit.dart';
import 'glossary_search_index.dart';
import 'glossary_search_query.dart';

/// [GlossarySearch] over an SQLite FTS5 index, ranked by BM25: a match in the
/// term counts most, then one in an alias, then one in the definition.
final class DriftGlossarySearch implements GlossarySearch {
  /// A search over [_database]. It closes the database on [close] when
  /// `closesDatabase`, which is false when the database is shared, as in
  /// `DriftSearchIndexes`.
  DriftGlossarySearch(
    this._database, {
    required this.bankId,
    this._closesDatabase = true,
  }) : _index = GlossarySearchIndex(_database, bankId: bankId);

  final SearchDatabase _database;
  final bool _closesDatabase;
  final GlossarySearchIndex _index;

  /// The bank whose glossary this search indexes and finds.
  final String bankId;

  final _indexing = IndexingGuard<Glossary>();

  @override
  Future<void> ensureIndexed(Glossary glossary) {
    return _indexing.ensure(glossary, _index.ensureIndexed);
  }

  @override
  Future<SearchResults<GlossarySearchHit>> search(
    GlossarySearchQuery query,
  ) async {
    final match = query.fts5Match;
    if (match == null) {
      return const SearchResults.empty();
    }
    await _indexing.running;

    final entries = _database.glossarySearchEntries;
    final rows = await _database
        .customSelect(
          'SELECT term_id, '
          '${entries.highlight(entries.term)} AS term, '
          '${entries.highlight(entries.aliases)} AS aliases, '
          '${entries.snippet(entries.definition, words: _snippetWords)} '
          'AS definition '
          'FROM ${entries.actualTableName} '
          'WHERE ${entries.actualTableName} MATCH ? AND bank_id = ? '
          'ORDER BY ${entries.bm25(_columnWeightsOf(entries))}, rowid '
          'LIMIT ? OFFSET ?',
          variables: [match.variable, Variable(bankId), ...query.pageVariables],
          readsFrom: {entries},
        )
        .get();

    return query.pageOf(
      rows,
      (row) => GlossarySearchHit(
        termId: row.read<String>('term_id'),
        term: row.readMarked('term').segmentedText,
        definition: row.readMarked('definition').segmentedText,
        // The first alias that matched.
        alias: row
            .readMarked('aliases')
            .split(aliasSeparator)
            .map((alias) => alias.matchedText)
            .nonNulls
            .firstOrNull,
      ),
    );
  }

  @override
  Future<void> close() async {
    if (_closesDatabase) {
      await _database.close();
    }
  }
}

/// How many words of a long definition a hit shows around the matches.
const _snippetWords = 24;

/// The BM25 weight of each searched column: a match in the term counts most,
/// then one in an alias, then one in the definition.
Map<GeneratedColumn<Object>, double> _columnWeightsOf(
  GlossarySearchEntries entries,
) {
  return {entries.term: 10, entries.aliases: 6, entries.definition: 1};
}
