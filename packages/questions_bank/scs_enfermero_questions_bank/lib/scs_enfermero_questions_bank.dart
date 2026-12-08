import 'package:quiz_questions/quiz_questions.dart';

/// The official nursing questions of the Servicio Canario de la Salud.
const scsEnfermeroQuestionBank = QuestionBankManifest(
  id: 'scs_enfermero',
  packageName: 'scs_enfermero_questions_bank',
  edition: 'enfermero_231130',
  // The list has no topics.
  sections: [QuestionSection(code: 'ENF', title: 'Enfermería')],
  // A placeholder: the question list doesn't say how long the exam is.
  exams: [ExamSpecification(id: 'simulacro', questionCount: 30)],
  defaultExamPresets: ExamPreset.standardPresets,
  hasGlossary: true,
);
