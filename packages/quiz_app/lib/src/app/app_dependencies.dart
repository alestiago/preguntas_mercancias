import 'dart:async';
import 'dart:math';

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'load_question_catalog.dart';
import 'quiz_app_configuration.dart';

final class AppDependencies {
  AppDependencies({
    required this.questionProgressStore,
    required this.examPresetStore,
    required this.settingsStore,
    required this.questionSearch,
    required this._loadQuestionCatalog,
    required LoadGlossary loadGlossary,
    Random? random,
  }) : _loadGlossary = cacheSuccessfulFuture(loadGlossary),
       random = random ?? Random();

  /// Opens the stores and the question bank of [configuration].
  factory AppDependencies.open(QuizAppConfiguration configuration) {
    final stores = openDriftStores(
      databaseName: configuration.storageName,
      bankId: configuration.questionBank.id,
      defaultExamPresets: configuration.questionBank.defaultExamPresets,
    );
    return AppDependencies(
      questionProgressStore: stores.questionProgressStore,
      examPresetStore: stores.examPresetStore,
      settingsStore: SharedPreferencesSettingsStore(
        keyPrefix: configuration.storageName,
      ),
      questionSearch: DriftQuestionSearch.open(
        databaseName: '${configuration.storageName}_search',
        bankId: configuration.questionBank.id,
      ),
      loadQuestionCatalog: loadQuestionCatalogFrom(configuration.questionBank),
      loadGlossary: loadGlossaryFrom(configuration.questionBank),
    );
  }

  final QuestionProgressStore questionProgressStore;
  final ExamPresetStore examPresetStore;
  final SettingsStore settingsStore;
  final QuestionSearch questionSearch;
  final LoadQuestionCatalog _loadQuestionCatalog;
  final LoadGlossary _loadGlossary;

  /// Loads the catalog, and the glossary with it, so that every screen after
  /// home finds the glossary loaded. Then it starts indexing the catalog for
  /// search in the background, so the search screen is usually ready when the
  /// user opens it.
  ///
  /// An indexing failure is ignored here: the search screen indexes again and
  /// shows the failure with a retry.
  late final LoadQuestionCatalog loadQuestionCatalog = cacheSuccessfulFuture(
    () async {
      final glossaryLoad = _loadGlossaryOnce();
      final catalog = await _loadQuestionCatalog();
      unawaited(
        questionSearch
            .ensureIndexed(catalog)
            .then<void>((_) {}, onError: (Object _) {}),
      );
      await glossaryLoad;
      return catalog;
    },
  );

  /// The terms that question prompts link to (ADR 0010). Empty until the
  /// catalog loads, and for a bank without a glossary.
  final WatchedValue<Glossary> glossary = WatchedValue(Glossary.empty);

  /// Draws exam questions. Tests and screenshots pass a seeded one.
  final Random random;

  Future<void>? _closeFuture;

  Future<void> close() {
    return _closeFuture ??= Future.wait<void>([
      Future<void>.sync(questionProgressStore.close),
      Future<void>.sync(examPresetStore.close),
      Future<void>.sync(settingsStore.close),
      Future<void>.sync(questionSearch.close),
      glossary.close(),
    ]);
  }

  /// Never fails: without its glossary, the app still works, with prompts in
  /// plain text, and the next catalog load tries again. The bank tests check
  /// that the bundled glossary loads.
  Future<void> _loadGlossaryOnce() async {
    try {
      glossary.value = await _loadGlossary();
    } on Object {
      // Plain prompts until the next load.
    }
  }
}
