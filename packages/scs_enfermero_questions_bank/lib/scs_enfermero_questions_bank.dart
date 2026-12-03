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
  // Their ids are stored user data (ADR 0008).
  defaultExamPresets: [
    ExamPreset(
      id: 'quick',
      name: 'Repaso rápido',
      questionCount: 10,
      feedback: ImmediateExamFeedback(),
    ),
    ExamPreset(id: 'long', name: 'Simulacro largo', questionCount: 60),
    ExamPreset(id: 'marathon', name: 'Maratón', questionCount: 120),
  ],
);
