import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// A [QuestionBankRepository] for a page tested alone, already loading
/// [catalog] (empty by default) and [glossary], as after home loaded them.
/// Closed after the test.
QuestionBankRepository testQuestionBank({
  QuestionCatalog? catalog,
  Glossary glossary = Glossary.empty,
}) {
  final bank = QuestionBankRepository(
    loadCatalog: () async => catalog ?? QuestionCatalog(const []),
    loadGlossary: () async => glossary,
  );
  addTearDown(bank.close);
  unawaited(bank.loadCatalog());
  return bank;
}
