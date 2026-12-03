import 'dart:async';
import 'dart:math';

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_search/quiz_search.dart';

import '../questions/load_questions.dart';
import 'quiz_app_configuration.dart';

final class AppDependencies {
  AppDependencies({
    required this.questionProgressStore,
    required this.examPresetStore,
    required this.settingsStore,
    required this.questionSearch,
    required LoadQuestionCatalog loadQuestionCatalog,
    Random? random,
  }) : loadQuestionCatalog = cacheSuccessfulFuture(
         _preparingSearch(loadQuestionCatalog, questionSearch),
       ),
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
    );
  }

  final QuestionProgressStore questionProgressStore;
  final ExamPresetStore examPresetStore;
  final SettingsStore settingsStore;
  final QuestionSearch questionSearch;
  final LoadQuestionCatalog loadQuestionCatalog;

  /// Draws exam questions. Tests and screenshots pass a seeded one.
  final Random random;

  Future<void>? _closeFuture;

  Future<void> close() {
    return _closeFuture ??= Future.wait<void>([
      Future<void>.sync(questionProgressStore.close),
      Future<void>.sync(examPresetStore.close),
      Future<void>.sync(settingsStore.close),
      Future<void>.sync(questionSearch.close),
    ]);
  }

  /// Loads the catalog, then starts indexing it for search in the background,
  /// so the search screen is usually ready when the user opens it.
  ///
  /// An indexing failure is ignored here: the search screen indexes again and
  /// shows the failure with a retry.
  static LoadQuestionCatalog _preparingSearch(
    LoadQuestionCatalog loadQuestionCatalog,
    QuestionSearch questionSearch,
  ) {
    return () async {
      final catalog = await loadQuestionCatalog();
      unawaited(
        questionSearch
            .ensureIndexed(catalog)
            .then<void>((_) {}, onError: (Object _) {}),
      );
      return catalog;
    };
  }
}
