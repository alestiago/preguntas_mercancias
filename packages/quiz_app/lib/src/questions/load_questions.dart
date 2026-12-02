import 'package:flutter/services.dart';
import 'package:quiz_questions/quiz_questions.dart';

typedef LoadQuestionCatalog = Future<QuestionCatalog> Function();

/// Loads [questionBank] from the app's bundled assets.
LoadQuestionCatalog loadQuestionCatalogFrom(QuestionBankManifest questionBank) {
  return QuestionBankLoader(
    manifest: questionBank,
    loadString: rootBundle.loadString,
  ).loadCatalog;
}

LoadQuestionCatalog cacheQuestionCatalog(LoadQuestionCatalog loadCatalog) {
  Future<QuestionCatalog>? cachedLoad;

  return () {
    final existingLoad = cachedLoad;
    if (existingLoad != null) {
      return existingLoad;
    }

    late final Future<QuestionCatalog> newLoad;
    newLoad = Future<QuestionCatalog>.sync(loadCatalog).then(
      (catalog) => catalog,
      onError: (Object error, StackTrace stackTrace) {
        if (identical(cachedLoad, newLoad)) {
          cachedLoad = null;
        }
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    cachedLoad = newLoad;
    return newLoad;
  };
}
