import 'package:flutter/services.dart';
import 'package:quiz_questions/quiz_questions.dart';

typedef LoadQuestionCatalog = Future<QuestionCatalog> Function();

typedef LoadGlossary = Future<Glossary> Function();

/// Loads [questionBank] from the app's bundled assets.
LoadQuestionCatalog loadQuestionCatalogFrom(QuestionBankManifest questionBank) {
  return QuestionBankLoader(
    manifest: questionBank,
    loadString: rootBundle.loadString,
  ).loadCatalog;
}

/// Loads the glossary of [questionBank] from the app's bundled assets: empty
/// if the bank has none.
LoadGlossary loadGlossaryFrom(QuestionBankManifest questionBank) {
  return QuestionBankLoader(
    manifest: questionBank,
    loadString: rootBundle.loadString,
  ).loadGlossary;
}
