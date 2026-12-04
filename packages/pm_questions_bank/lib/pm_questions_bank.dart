import 'package:quiz_questions/quiz_questions.dart';

/// The official mercancías questions.
const pmQuestionBank = QuestionBankManifest(
  id: 'mercancias',
  packageName: 'pm_questions_bank',
  edition: 'pm_260326',
  filePrefix: 'pm',
  sections: [
    QuestionSection(code: '1A'),
    QuestionSection(code: '1B'),
    QuestionSection(code: '1C'),
    QuestionSection(code: '1D'),
    QuestionSection(code: '1E'),
    QuestionSection(code: '1F'),
    QuestionSection(code: '1G'),
    QuestionSection(code: '1H'),
  ],
  exams: [ExamSpecification(id: 'simulacro', questionCount: 30)],
  defaultExamPresets: ExamPreset.standardPresets,
);
