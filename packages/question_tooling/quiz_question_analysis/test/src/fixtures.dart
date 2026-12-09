import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:quiz_question_compiler/quiz_question_compiler.dart';

// Local to this package: the shared helpers in quiz_app_test need Flutter,
// and this package is pure Dart.

const testSection = QuestionSection(code: 'S1', title: 'Section one');

const testManifest = QuestionBankManifest(
  id: 'bank',
  packageName: 'some_bank',
  edition: 'edition_1',
  sections: [testSection],
  exams: [ExamSpecification(id: 'simulacro', questionCount: 2)],
);

/// A question with [answers] in the order A–D, keyed [key].
Question question(
  String code,
  List<String> answers, {
  String prompt = '¿Qué dice la norma?',
  String key = 'A',
  bool shuffleable = true,
  String? reference,
}) {
  return Question(
    code: code,
    section: testSection.code,
    prompt: prompt,
    answers: [
      for (final (index, text) in answers.indexed)
        QuestionAnswer(option: QuestionOption.values[index], text: text),
    ],
    correctOption: QuestionOption.fromCode(key),
    shuffleable: shuffleable,
    reference: reference,
  );
}

/// [questions] ready for an analysis, with [labels] as reviewed polarities.
BankAnalysisInput inputOf(
  List<Question> questions, {
  PolarityLabels labels = PolarityLabels.empty,
}) {
  return BankAnalysisInput(
    manifest: testManifest,
    questions: [
      for (final item in questions)
        AnalyzedQuestion(item, polarityLabels: labels),
    ],
  );
}

/// The rows of the first [ProportionTable] of [section], by label.
Map<String, Proportion> proportionsOf(ReportSection section, {int table = 0}) {
  final tables = section.blocks.whereType<ProportionTable>().toList();
  return {for (final row in tables[table].rows) row.label: row.proportion};
}
