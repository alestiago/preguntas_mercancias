import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';
import 'package:transporte_mercancias_questions_bank/transporte_mercancias_questions_bank.dart';

void main() {
  test('identifies the bank and its exam', () {
    // Stored with the user's answers.
    expect(transporteMercanciasQuestionBank.id, 'mercancias');
    expect(transporteMercanciasQuestionBank.edition, 'pm_260326');
    expect(
      transporteMercanciasQuestionBank.exams.single,
      const ExamSpecification(id: 'simulacro', questionCount: 30),
    );
  });

  test('ships the simulacro presets a new user starts with', () {
    // Their ids are stored with the user's presets (ADR 0008).
    expect(
      transporteMercanciasQuestionBank.defaultExamPresets.map(
        (preset) => preset.id,
      ),
      ['quick', 'long', 'marathon'],
    );
    expect(
      transporteMercanciasQuestionBank.defaultExamPresets.map(
        (preset) => preset.questionCount,
      ),
      [10, 60, 120],
    );
  });

  test('loads every question', () async {
    final catalog = await loadCompiledQuestionBank(
      transporteMercanciasQuestionBank,
    );

    expect(catalog.questions, hasLength(4475));
    expect(
      catalog.bySection.keys,
      transporteMercanciasQuestionBank.sections.map((section) => section.code),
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
