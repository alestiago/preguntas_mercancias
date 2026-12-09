import 'dart:async';
import 'dart:math';

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_analytics/quiz_analytics.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import '../navigation/analytics_navigator_observer.dart';
import 'load_question_catalog.dart';
import 'quiz_app_configuration.dart';

final class AppDependencies {
  AppDependencies({
    required this.questionProgressStore,
    required this.examPresetStore,
    required this.settingsStore,
    required this.questionSearch,
    required this.glossarySearch,
    required this._loadQuestionCatalog,
    required LoadGlossary loadGlossary,
    this._closeSearchIndexes,
    this.analytics = const NoopAnalytics(),
    Random? random,
  }) : _loadGlossary = cacheSuccessfulFuture(loadGlossary),
       random = random ?? Random();

  /// Opens the stores and the question bank of [configuration]. Events go to
  /// [analytics], which the app chose.
  factory AppDependencies.open(
    QuizAppConfiguration configuration, {
    Analytics analytics = const NoopAnalytics(),
  }) {
    final stores = openDriftStores(
      databaseName: configuration.storageName,
      bankId: configuration.questionBank.id,
      defaultExamPresets: configuration.questionBank.defaultExamPresets,
    );
    // One index database for every search (ADR 0004).
    final searchIndexes = DriftSearchIndexes.open(
      databaseName: '${configuration.storageName}_search',
      bankId: configuration.questionBank.id,
    );
    return AppDependencies(
      questionProgressStore: stores.questionProgressStore,
      examPresetStore: stores.examPresetStore,
      settingsStore: SharedPreferencesSettingsStore(
        keyPrefix: configuration.storageName,
      ),
      questionSearch: searchIndexes.questions,
      glossarySearch: searchIndexes.glossary,
      closeSearchIndexes: searchIndexes.close,
      loadQuestionCatalog: loadQuestionCatalogFrom(configuration.questionBank),
      loadGlossary: loadGlossaryFrom(configuration.questionBank),
      analytics: analytics,
    );
  }

  final QuestionProgressStore questionProgressStore;
  final ExamPresetStore examPresetStore;
  final SettingsStore settingsStore;
  final QuestionSearch questionSearch;

  /// Counts what users do. Sends nothing until the user's choice enables it,
  /// and nothing at all in builds without a provider, tests and screenshots.
  final Analytics analytics;

  /// Counts the screens the user sees with [analytics]. One for the app's
  /// navigator, made once.
  late final AnalyticsNavigatorObserver analyticsNavigatorObserver =
      AnalyticsNavigatorObserver(analytics);

  /// Finds glossary terms. Indexed in the background once the glossary loads.
  final GlossarySearch glossarySearch;

  /// Closes the database the searches share, after them. Null when the
  /// searches own their storage, as fakes do.
  final Future<void> Function()? _closeSearchIndexes;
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
      _closeSearches(),
      glossary.close(),
    ]);
  }

  Future<void> _closeSearches() async {
    await Future.wait<void>([
      Future<void>.sync(questionSearch.close),
      Future<void>.sync(glossarySearch.close),
    ]);
    await _closeSearchIndexes?.call();
  }

  /// Never fails: without its glossary, the app still works, with prompts in
  /// plain text, and the next catalog load tries again. The bank tests check
  /// that the bundled glossary loads.
  ///
  /// Once loaded, it starts indexing the glossary for search in the
  /// background. An indexing failure is ignored here: the glossary page
  /// indexes again when it searches, and shows the failure with a retry.
  Future<void> _loadGlossaryOnce() async {
    final Glossary loaded;
    try {
      loaded = await _loadGlossary();
    } on Object {
      // Plain prompts until the next load.
      return;
    }
    glossary.value = loaded;
    unawaited(
      glossarySearch
          .ensureIndexed(loaded)
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }
}
