import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// The content of one question bank: its questions and the glossary their
/// prompts link to (ADR 0010, ADR 0011).
///
/// Loads them once, from wherever the app keeps them. A successful load is
/// shared by every caller, also by those that call while it runs. A failed one
/// is forgotten, so the next call tries again.
final class QuestionBankRepository {
  /// Loads the questions with [loadCatalog] and the glossary with
  /// [loadGlossary], such as a [QuestionBankLoader]'s.
  QuestionBankRepository({
    required this._loadCatalog,
    required this._loadGlossary,
  });

  /// The bank that [loader] reads.
  QuestionBankRepository.fromLoader(QuestionBankLoader loader)
    : this(loadCatalog: loader.loadCatalog, loadGlossary: loader.loadGlossary);

  final Future<QuestionCatalog> Function() _loadCatalog;
  final Future<Glossary> Function() _loadGlossary;
  final WatchedValue<Glossary> _glossary = WatchedValue(Glossary.empty);

  late final Future<QuestionCatalog> Function() _catalog =
      cacheSuccessfulFuture(() async {
        final glossaryLoad = _loadGlossaryQuietly();
        final catalog = await _loadCatalog();
        await glossaryLoad;
        return catalog;
      });

  /// The bank's questions. The glossary loads with them, so every screen
  /// after the first finds it loaded.
  Future<QuestionCatalog> loadCatalog() => _catalog();

  /// The glossary: empty until it loads, and for a bank without one.
  Glossary get glossary => _glossary.value;

  /// The glossary now, then when it loads.
  Stream<Glossary> watchGlossary() => _glossary.watch();

  /// Ends every [watchGlossary]. Only the owner of the repository calls it.
  Future<void> close() => _glossary.close();

  /// Never fails: without its glossary the app still works, with prompts in
  /// plain text, and a later catalog load tries again. The bank tests check
  /// that each bundled glossary loads.
  Future<void> _loadGlossaryQuietly() async {
    try {
      _glossary.value = await _loadGlossary();
    } on Object {
      // Plain prompts until the next load.
    }
  }
}
