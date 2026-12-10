import 'package:flutter/services.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// The bank of [questionBank], read from the app's bundled assets.
QuestionBankRepository bundledQuestionBank(QuestionBankManifest questionBank) {
  return QuestionBankRepository.fromLoader(
    QuestionBankLoader(
      manifest: questionBank,
      loadString: rootBundle.loadString,
    ),
  );
}
