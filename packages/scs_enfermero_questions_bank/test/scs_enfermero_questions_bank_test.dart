import 'package:quiz_questions/question_compiler.dart';
import 'package:scs_enfermero_questions_bank/scs_enfermero_questions_bank.dart';
import 'package:test/test.dart';

void main() {
  test('identifies the bank', () {
    // Stored with the user's answers.
    expect(scsEnfermeroQuestionBank.id, 'scs_enfermero');
    expect(scsEnfermeroQuestionBank.sections.single.code, 'ENF');
  });

  test('loads every question', () async {
    final catalog = await loadCompiledQuestionBank(scsEnfermeroQuestionBank);

    expect(catalog.questions, hasLength(540));
    expect(catalog.bySection.keys, ['ENF']);
    expect(catalog.questions.first.code, 'ENF23-001');
    expect(catalog.questions.first.correctOption, QuestionOption.c);
    expect(
      catalog.questions.where((question) => !question.shuffleable),
      hasLength(93),
    );
    expect(
      catalog.questions.every((question) => question.reference == null),
      isTrue,
    );
  });
}
