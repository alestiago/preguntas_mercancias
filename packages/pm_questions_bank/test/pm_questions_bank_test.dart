import 'dart:io';

import 'package:pm_questions_bank/pm_questions_bank.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  test('identifies the bank and its exam', () {
    // Stored with the user's answers.
    expect(pmQuestionBank.id, 'mercancias');
    expect(pmQuestionBank.edition, 'pm_260326');
    expect(
      pmQuestionBank.exams.single,
      const ExamSpecification(id: 'simulacro', questionCount: 30),
    );
  });

  test('loads every question', () async {
    final catalog = await QuestionBankLoader(
      manifest: pmQuestionBank,
      loadString: (key) =>
          File(key.replaceFirst('packages/pm_questions_bank/', ''))
              .readAsString(),
    ).loadCatalog();

    expect(catalog.questions, hasLength(4475));
    expect(
      catalog.bySection.keys,
      pmQuestionBank.sections.map((section) => section.code),
    );
    expect(catalog.questions.first.code, '1A01001');
    expect(catalog.questions.first.correctOption, QuestionOption.b);
    expect(
      catalog.questions.every(
        (question) =>
            question.reference != null &&
            question.code.startsWith(question.section),
      ),
      isTrue,
    );
  });
}
