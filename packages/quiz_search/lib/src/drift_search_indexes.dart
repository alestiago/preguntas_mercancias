import 'package:flutter/foundation.dart' show visibleForTesting;

import 'database/search_database.dart';
import 'glossary/drift_glossary_search.dart';
import 'glossary/glossary_search.dart';
import 'question/drift_question_search.dart';
import 'question/question_search.dart';

/// Every search of one bank, over one index database that they share.
///
/// Open it once per app. Its searches don't close the database; [close] does.
final class DriftSearchIndexes {
  /// Every search over [_database], such as one in memory in tests.
  @visibleForTesting
  DriftSearchIndexes(this._database, {required String bankId})
    : questions = DriftQuestionSearch(
        _database,
        bankId: bankId,
        closesDatabase: false,
      ),
      glossary = DriftGlossarySearch(
        _database,
        bankId: bankId,
        closesDatabase: false,
      );

  /// Opens the index file called [databaseName].
  ///
  /// The file holds nothing that can't be rebuilt, but apps that share a web
  /// origin still need different names.
  factory DriftSearchIndexes.open({
    required String databaseName,
    required String bankId,
  }) {
    return DriftSearchIndexes(
      SearchDatabase.named(databaseName),
      bankId: bankId,
    );
  }

  final SearchDatabase _database;

  final QuestionSearch questions;
  final GlossarySearch glossary;

  Future<void>? _closing;

  /// Closes the database, once. The searches can't be used after it.
  Future<void> close() => _closing ??= _database.close();
}
