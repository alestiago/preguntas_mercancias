import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:quiz_questions/quiz_questions.dart';

import '../database/search_database.dart';

/// Keeps one bank's rows in the glossary index in step with its glossary.
final class GlossarySearchIndex {
  GlossarySearchIndex(this._database, {required this.bankId});

  final SearchDatabase _database;

  /// The bank whose rows this index reads and writes.
  final String bankId;

  /// Rebuilds the bank's rows unless they were built from the same glossary.
  ///
  /// Returns whether it rebuilt them. The check and the rebuild share one
  /// transaction, so two calls never rebuild the same glossary twice, and
  /// readers never see a half-built index.
  Future<bool> ensureIndexed(Glossary glossary) {
    final rows = [for (final term in glossary.terms) _rowFor(term)];
    final fingerprint = _fingerprintOf(rows);
    final entries = _database.glossarySearchEntries;
    final states = _database.glossarySearchBankStates;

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
            GlossarySearchEntriesCompanion.insert(
              bankId: bankId,
              termId: row.termId,
              term: row.term,
              aliases: row.aliases,
              definition: row.definition,
            ),
        ]);
      });
      await _database
          .into(states)
          .insertOnConflictUpdate(
            GlossarySearchBankStatesCompanion.insert(
              bankId: bankId,
              fingerprint: fingerprint,
            ),
          );
      return true;
    });
  }
}

/// The fingerprint of what the index stores for [glossary]: equal for two
/// glossaries exactly when their index rows would be equal.
@visibleForTesting
String glossarySearchFingerprint(Glossary glossary) {
  return _fingerprintOf([for (final term in glossary.terms) _rowFor(term)]);
}

/// Bump it when [_rowFor] changes what it derives from a term, so every
/// index is rebuilt even though the glossary did not change.
const _rowFormatVersion = 1;

typedef _Row = ({
  String termId,
  String term,
  String aliases,
  String definition,
});

_Row _rowFor(GlossaryTerm term) {
  return (
    termId: term.id,
    term: term.term,
    aliases: term.aliases.join(aliasSeparator),
    definition: term.definition,
  );
}

/// Joins the aliases of a term in its row, so a hit can tell which one
/// matched.
const aliasSeparator = '\n';

String _fingerprintOf(List<_Row> rows) {
  final encoded = jsonEncode([
    _rowFormatVersion,
    for (final row in rows) [row.termId, row.term, row.aliases, row.definition],
  ]);
  return sha256.convert(utf8.encode(encoded)).toString();
}
