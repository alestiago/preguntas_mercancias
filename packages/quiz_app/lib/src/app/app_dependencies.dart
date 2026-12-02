import 'dart:async';
import 'dart:math';

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

import '../questions/load_questions.dart';
import 'quiz_app_configuration.dart';

final class AppDependencies {
  AppDependencies({
    required this.questionProgressStore,
    required this.settingsStore,
    required LoadQuestionCatalog loadQuestionCatalog,
    Random? random,
  }) : loadQuestionCatalog = cacheSuccessfulFuture(loadQuestionCatalog),
       random = random ?? Random();

  /// Opens the stores and the question bank of [configuration].
  factory AppDependencies.open(QuizAppConfiguration configuration) {
    return AppDependencies(
      questionProgressStore: DriftQuestionProgressStore.open(
        databaseName: configuration.storageName,
        bankId: configuration.questionBank.id,
      ),
      settingsStore: SharedPreferencesSettingsStore(
        keyPrefix: configuration.storageName,
      ),
      loadQuestionCatalog: loadQuestionCatalogFrom(configuration.questionBank),
    );
  }

  final QuestionProgressStore questionProgressStore;
  final SettingsStore settingsStore;
  final LoadQuestionCatalog loadQuestionCatalog;

  /// Draws exam questions. Tests and screenshots pass a seeded one.
  final Random random;

  Future<void>? _closeFuture;

  Future<void> close() {
    return _closeFuture ??= Future.wait<void>([
      Future<void>.sync(questionProgressStore.close),
      Future<void>.sync(settingsStore.close),
    ]);
  }
}
