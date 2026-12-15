import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:scs_celador_questions_bank/scs_celador_questions_bank.dart';
import 'package:test/test.dart';

void main() {
  const bank = scsCeladorQuestionBank;

  test('identifies the bank and its bundled asset', () {
    expect(bank.id, 'scs_celador');
    expect(bank.sections.single.code, 'CEL');
    expect(
      bank.assetKey(bank.sections.single),
      'packages/scs_celador_questions_bank/assets/celador_231228_json/CEL.json',
    );
  });

  test('uses the 2022 exam rules and standard practice presets', () {
    final exam = bank.exams.single;
    expect(exam.id, 'simulacro');
    expect(exam.questionCount, 50);
    expect(exam.scoring.maxPoints(exam.questionCount), 60);
    expect(
      exam.scoring.points(
        correctCount: 25,
        incorrectCount: 20,
        unansweredCount: 5,
      ),
      30,
    );
    expect(bank.defaultExamPresets, ExamPreset.standardPresets);
  });

  test('loads the published answer key in question order', () async {
    // Read independently from the PDF, 50 questions per line.
    const key =
        'CBBCCDACACCCCCCCBCDCCABADCDCBBACCAABCAADCCDCCCCCCC'
        'BCCDACBBDCBAAAABDDADDCBABCBDACABBCCDBCDADBBDAACBAA'
        'DBCBCBDCCDDAABDCDACCCDDDDBBBDADCCCBADDCACCDCDABBBA'
        'DDDDDBCDACACDADCDBBABCCDCADDCBDCADCDBCDCDDACBCCBBB'
        'DDDCCCBBCDACDADBCBAADCBDCACAACBDCCDCBCACDDCDACCCBB'
        'DCBACBCCBCBBDCDCADBDBDCDDBCDDDDDCDCBCCBCCDCADDBCDA';
    final catalog = await loadCompiledQuestionBank(bank);
    expect(catalog.bySection.keys, ['CEL']);
    expect(catalog.questions, hasLength(key.length));
    for (final (index, question) in catalog.questions.indexed) {
      final code = 'CEL23-${(index + 1).toString().padLeft(3, '0')}';
      expect(question.code, code);
      expect(question.correctOption.code, key[index], reason: code);
    }
  });

  test('keeps the order when an answer refers to other options', () async {
    final catalog = await loadCompiledQuestionBank(bank);
    final fixed = catalog.questions.where((question) => !question.shuffleable);
    expect(fixed, hasLength(73));
    // 118 refers to letters, 207 to all the other options. In 1 the
    // responses are the patient's, so they do not depend on option order.
    expect(catalog.byCode['CEL23-118']!.shuffleable, isFalse);
    expect(catalog.byCode['CEL23-207']!.shuffleable, isFalse);
    expect(catalog.byCode['CEL23-001']!.shuffleable, isTrue);
  });

  test(
    'loads the glossary and resolves every prompt link to a sourced term',
    () async {
      expect(bank.hasGlossary, isTrue);
      final glossary = await loadCompiledGlossary(bank);
      final catalog = await loadCompiledQuestionBank(bank);

      expect(glossary.terms, isNotEmpty);
      for (final term in glossary.terms) {
        expect(term.source, isNotNull, reason: term.id);
      }
      for (final question in catalog.questions) {
        for (final link in question.promptTerms) {
          expect(
            glossary.termOf(link.termId),
            isNotNull,
            reason: question.code,
          );
        }
      }
    },
  );

  test('distinguishes fire emergencies from clinical emergencies', () async {
    final catalog = await loadCompiledQuestionBank(bank);
    final linked = {
      for (final question in catalog.questions)
        for (final link in question.promptTerms)
          if (link.termId == 'emergencia_sanitaria')
            question.code: question.prompt.substring(link.start, link.end),
    };
    expect(linked, {'CEL23-287': 'emergencia'});
    expect(
      catalog.byCode['CEL23-218']!.promptTerms.single.termId,
      'epi_incendios',
    );
  });

  test('links the quoted name of the scoop stretcher', () async {
    final catalog = await loadCompiledQuestionBank(bank);
    final question = catalog.byCode['CEL23-299']!;
    final link = question.promptTerms.single;
    expect(link.termId, 'camilla_cuchara');
    expect(
      question.prompt.substring(link.start, link.end),
      'de cuchara o de tijera',
    );
  });
}
