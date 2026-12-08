import 'package:drift/drift.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../core/fts5/fts5_functions.dart';
import '../core/fts5/fts5_marked.dart';
import '../core/fts5/fts5_search_query.dart';
import '../core/indexing_guard.dart';
import '../database/search_database.dart';
import 'question_search_index.dart';
import 'question_search.dart';
import 'question_search_query.dart';
import 'question_search_results.dart';

/// [QuestionSearch] over an SQLite FTS5 index, ranked by BM25.
final class DriftQuestionSearch implements QuestionSearch {
  /// A search over [_database]. It closes the database on [close] when
  /// `closesDatabase`, which is false when the database is shared, as in
  /// `DriftSearchIndexes`.
  DriftQuestionSearch(
    this._database, {
    required this.bankId,
    this._closesDatabase = true,
  }) : _index = QuestionSearchIndex(_database, bankId: bankId);

  final SearchDatabase _database;
  final bool _closesDatabase;
  final QuestionSearchIndex _index;

  /// The bank whose questions this search indexes and finds.
  final String bankId;

  final _indexing = IndexingGuard<QuestionCatalog>();

  @override
  Future<void> ensureIndexed(QuestionCatalog catalog) {
    return _indexing.ensure(catalog, _index.ensureIndexed);
  }

  @override
  Future<QuestionSearchResults> search(QuestionSearchQuery query) async {
    final match = query.fts5Match;
    if (match == null) {
      return const QuestionSearchResults.empty();
    }
    await _indexing.running;

    final entries = _database.questionSearchEntries;
    final sections = _SectionFilter(query.sections);
    final rows = await _database
        .customSelect(
          'SELECT code, '
          '${entries.snippet(entries.prompt, words: _snippetWords)} AS prompt, '
          '${entries.highlight(entries.reference)} AS reference '
          'FROM ${entries.actualTableName} '
          'WHERE ${entries.actualTableName} MATCH ? AND bank_id = ? '
          '${sections.sql}'
          'ORDER BY ${entries.bm25(_columnWeightsOf(entries))}, rowid '
          'LIMIT ? OFFSET ?',
          variables: [
            match.variable,
            Variable(bankId),
            ...sections.variables,
            ...query.pageVariables,
          ],
          readsFrom: {entries},
        )
        .get();

    return query.pageOf(
      rows,
      (row) => QuestionSearchHit(
        questionCode: row.read<String>('code'),
        prompt: row.readMarked('prompt').segmentedText,
        reference: row.readMarked('reference').matchedText,
      ),
    );
  }

  @override
  Future<List<String>> findAllCodes(QuestionSearchQuery query) async {
    final match = query.fts5Match;
    if (match == null) {
      return const [];
    }
    await _indexing.running;

    final entries = _database.questionSearchEntries;
    final sections = _SectionFilter(query.sections);
    final rows = await _database
        .customSelect(
          'SELECT code FROM ${entries.actualTableName} '
          'WHERE ${entries.actualTableName} MATCH ? AND bank_id = ? '
          '${sections.sql}'
          'ORDER BY ${entries.bm25(_columnWeightsOf(entries))}, rowid',
          variables: [match.variable, Variable(bankId), ...sections.variables],
          readsFrom: {entries},
        )
        .get();
    return List.unmodifiable([
      for (final row in rows) row.read<String>('code'),
    ]);
  }

  @override
  Future<void> close() async {
    if (_closesDatabase) {
      await _database.close();
    }
  }
}

/// The `AND section IN (…)` condition of a query, or nothing when it
/// searches every section.
final class _SectionFilter {
  _SectionFilter(Set<String> sections) : _sections = sections.toList()..sort();

  final List<String> _sections;

  String get sql => _sections.isEmpty
      ? ''
      : 'AND section IN (${List.filled(_sections.length, '?').join(', ')}) ';

  List<Variable<String>> get variables => [
    for (final section in _sections) Variable(section),
  ];
}

/// How many words of a long prompt the result shows around the matches.
const _snippetWords = 40;

/// The BM25 weight of each searched column: a match in the code counts most,
/// then the prompt, the reference and the answers.
Map<GeneratedColumn<Object>, double> _columnWeightsOf(
  QuestionSearchEntries entries,
) {
  return {
    entries.code: 10,
    entries.prompt: 5,
    entries.reference: 3,
    entries.answers: 1,
  };
}
