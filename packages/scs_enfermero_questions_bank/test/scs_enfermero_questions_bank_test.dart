import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:scs_enfermero_questions_bank/scs_enfermero_questions_bank.dart';
import 'package:test/test.dart';

void main() {
  test('identifies the bank', () {
    // Stored with the user's answers.
    expect(scsEnfermeroQuestionBank.id, 'scs_enfermero');
    expect(scsEnfermeroQuestionBank.sections.single.code, 'ENF');
  });

  test('ships the simulacro presets a new user starts with', () {
    // Their ids are stored with the user's presets (ADR 0008).
    expect(
      scsEnfermeroQuestionBank.defaultExamPresets.map((preset) => preset.id),
      ['quick', 'long', 'marathon'],
    );
    expect(
      scsEnfermeroQuestionBank.defaultExamPresets.map(
        (preset) => preset.questionCount,
      ),
      [10, 60, 120],
    );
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

  test('every term of a question is in the glossary', () async {
    final catalog = await loadCompiledQuestionBank(scsEnfermeroQuestionBank);
    final glossary = await loadCompiledGlossary(scsEnfermeroQuestionBank);

    for (final question in catalog.questions) {
      for (final term in question.promptTerms) {
        expect(glossary.termOf(term.termId), isNotNull, reason: question.code);
      }
    }
  });

  test('links EPOC where its questions first mention it', () async {
    final catalog = await loadCompiledQuestionBank(scsEnfermeroQuestionBank);

    final linked = {
      for (final question in catalog.questions)
        for (final term in question.promptTerms)
          if (term.termId == 'epoc')
            question.code: question.prompt.substring(term.start, term.end),
    };
    expect(linked, {'ENF23-343': 'EPOC', 'ENF23-347': 'EPOC'});
  });
}
