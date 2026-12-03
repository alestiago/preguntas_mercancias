import 'package:drift/drift.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'database/fts5_query.dart';
import 'database/question_search_database.dart';
import 'database/question_search_index.dart';
import 'highlighted_text.dart';
import 'question_search.dart';
import 'question_search_query.dart';
import 'question_search_results.dart';

/// [QuestionSearch] over an SQLite FTS5 index, ranked by BM25.
final class DriftQuestionSearch implements QuestionSearch {
  DriftQuestionSearch(this._database, {required this.bankId})
    : _index = QuestionSearchIndex(_database, bankId: bankId);

  /// Opens the index file called [databaseName].
  ///
  /// The file holds nothing that can't be rebuilt, but apps that share a web
  /// origin still need different names.
  factory DriftQuestionSearch.open({
    required String databaseName,
    required String bankId,
  }) {
    return DriftQuestionSearch(
      QuestionSearchDatabase.named(databaseName),
      bankId: bankId,
    );
  }

  final QuestionSearchDatabase _database;
  final QuestionSearchIndex _index;

  /// The bank whose questions this search indexes and finds.
  final String bankId;

  QuestionCatalog? _indexedCatalog;
  Future<void>? _indexing;

  @override
  Future<void> ensureIndexed(QuestionCatalog catalog) {
    final current = _indexing;
    if (current != null && identical(catalog, _indexedCatalog)) {
      return current;
    }

    final indexing = _index.ensureIndexed(catalog).then<void>((_) {});
    _indexedCatalog = catalog;
    _indexing = indexing;
    // A failed indexing is retried on the next call. The caller still gets
    // the error from the future returned below.
    indexing.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_indexing, indexing)) {
          _indexing = null;
          _indexedCatalog = null;
        }
      },
    );
    return indexing;
  }

  @override
  Future<QuestionSearchResults> search(QuestionSearchQuery query) async {
    final match = query.isEmpty ? null : fts5QueryFor(query.text);
    if (match == null) {
      return QuestionSearchResults.empty;
    }
    await _indexing;

    final sections = query.sections.toList()..sort();
    final rows = await _database
        .customSelect(
          'SELECT code, '
          "snippet(question_search_entries, 3, ?, ?, '…', $_snippetWords) "
          'AS prompt, '
          'highlight(question_search_entries, 5, ?, ?) AS reference '
          'FROM question_search_entries '
          'WHERE question_search_entries MATCH ? AND bank_id = ? '
          '${sections.isEmpty ? '' : 'AND section IN (${List.filled(sections.length, '?').join(', ')}) '}'
          'ORDER BY bm25(question_search_entries, $_columnWeights), rowid '
          'LIMIT ? OFFSET ?',
          variables: [
            const Variable(_highlightStart),
            const Variable(_highlightEnd),
            const Variable(_highlightStart),
            const Variable(_highlightEnd),
            Variable(match),
            Variable(bankId),
            for (final section in sections) Variable(section),
            // One more than asked, to know whether there is a next page.
            Variable(query.limit + 1),
            Variable(query.offset),
          ],
          readsFrom: {_database.questionSearchEntries},
        )
        .get();

    final hits = [
      for (final row in rows.take(query.limit))
        QuestionSearchHit(
          questionCode: row.read<String>('code'),
          prompt: _highlightedTextOf(row.read<String>('prompt')),
          reference: _matchedTextOf(row.read<String>('reference')),
        ),
    ];
    return QuestionSearchResults(
      hits: hits,
      hasMore: rows.length > query.limit,
    );
  }

  @override
  Future<List<String>> findAllCodes(QuestionSearchQuery query) async {
    final match = query.isEmpty ? null : fts5QueryFor(query.text);
    if (match == null) {
      return const [];
    }
    await _indexing;

    final sections = query.sections.toList()..sort();
    final rows = await _database
        .customSelect(
          'SELECT code FROM question_search_entries '
          'WHERE question_search_entries MATCH ? AND bank_id = ? '
          '${sections.isEmpty ? '' : 'AND section IN (${List.filled(sections.length, '?').join(', ')}) '}'
          'ORDER BY bm25(question_search_entries, $_columnWeights), rowid',
          variables: [
            Variable(match),
            Variable(bankId),
            for (final section in sections) Variable(section),
          ],
          readsFrom: {_database.questionSearchEntries},
        )
        .get();
    return List.unmodifiable([
      for (final row in rows) row.read<String>('code'),
    ]);
  }

  @override
  Future<void> close() => _database.close();
}

/// How many words of a long prompt the result shows around the matches.
const _snippetWords = 40;

/// BM25 weight of each column, in table order: bank_id, code, section,
/// prompt, answers, reference. A match in the code counts most, then the
/// prompt, the reference and the answers.
const _columnWeights = '0.0, 10.0, 0.0, 5.0, 1.0, 3.0';

/// Private-use characters that mark matches in `snippet()` and `highlight()`
/// output. Question text never contains them.
const _highlightStart = '';
const _highlightEnd = '';

/// [marked] without its markers, with the marked ranges as highlights.
HighlightedText _highlightedTextOf(String marked) {
  final text = StringBuffer();
  final highlights = <TextHighlight>[];
  int? start;
  for (final character in marked.split('')) {
    if (character == _highlightStart) {
      start ??= text.length;
    } else if (character == _highlightEnd) {
      if (start != null && text.length > start) {
        highlights.add(TextHighlight(start, text.length));
      }
      start = null;
    } else {
      text.write(character);
    }
  }
  if (start != null && text.length > start) {
    highlights.add(TextHighlight(start, text.length));
  }
  return HighlightedText(text.toString(), highlights);
}

/// Like [_highlightedTextOf], or null when nothing in [marked] matched.
HighlightedText? _matchedTextOf(String marked) {
  if (!marked.contains(_highlightStart)) {
    return null;
  }
  return _highlightedTextOf(marked);
}
