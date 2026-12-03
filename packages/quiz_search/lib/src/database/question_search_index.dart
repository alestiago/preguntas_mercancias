import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:quiz_questions/quiz_questions.dart';

import 'question_search_database.dart';

/// Keeps one bank's rows in the search index in step with its catalog.
final class QuestionSearchIndex {
  QuestionSearchIndex(this._database, {required this.bankId});

  final QuestionSearchDatabase _database;

  /// The bank whose rows this index reads and writes.
  final String bankId;

  /// Rebuilds the bank's rows unless they were built from the same catalog.
  ///
  /// Returns whether it rebuilt them. The check and the rebuild share one
  /// transaction, so two calls never rebuild the same catalog twice.
  Future<bool> ensureIndexed(QuestionCatalog catalog) {
    final rows = [for (final question in catalog.questions) _rowFor(question)];
    final fingerprint = _fingerprintOf(rows);
    final entries = _database.questionSearchEntries;
    final states = _database.questionSearchBankStates;

    return _database.transaction(() async {
      final state = await (_database.select(
        states,
      )..where((state) => state.bankId.equals(bankId))).getSingleOrNull();
      if (state?.fingerprint == fingerprint) {
        return false;
      }

      await (_database.delete(
        entries,
      )..where((entry) => entry.bankId.equals(bankId))).go();
      await _database.batch((batch) {
        batch.insertAll(entries, [
          for (final row in rows)
            QuestionSearchEntriesCompanion.insert(
              bankId: bankId,
              code: row.code,
              section: row.section,
              prompt: row.prompt,
              answers: row.answers,
              reference: row.reference,
            ),
        ]);
      });
      await _database
          .into(states)
          .insertOnConflictUpdate(
            QuestionSearchBankStatesCompanion.insert(
              bankId: bankId,
              fingerprint: fingerprint,
            ),
          );
      return true;
    });
  }
}

/// The fingerprint of what the index stores for [catalog]: equal for two
/// catalogs exactly when their index rows would be equal.
@visibleForTesting
String questionSearchFingerprint(QuestionCatalog catalog) {
  return _fingerprintOf([
    for (final question in catalog.questions) _rowFor(question),
  ]);
}

/// Bump it when [_rowFor] changes what it derives from a question, so every
/// index is rebuilt even though the questions did not change.
const _rowFormatVersion = 1;

typedef _Row = ({
  String code,
  String section,
  String prompt,
  String answers,
  String reference,
});

_Row _rowFor(Question question) {
  return (
    code: question.code,
    section: question.section,
    prompt: question.prompt,
    answers: question.answers.map((answer) => answer.text).join('\n'),
    reference: question.reference ?? '',
  );
}

String _fingerprintOf(List<_Row> rows) {
  final encoded = jsonEncode([
    _rowFormatVersion,
    for (final row in rows)
      [row.code, row.section, row.prompt, row.answers, row.reference],
  ]);
  return sha256.convert(utf8.encode(encoded)).toString();
}
