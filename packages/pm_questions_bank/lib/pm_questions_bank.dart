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
