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
