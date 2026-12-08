import 'package:quiz_questions/quiz_questions.dart';

/// The official mercancías questions.
const transporteMercanciasQuestionBank = QuestionBankManifest(
  id: 'mercancias',
  packageName: 'transporte_mercancias_questions_bank',
  edition: 'pm_260326',
  filePrefix: 'pm',
  // The subjects of Regulation (EC) No 1071/2009, Annex I, in its order.
  sections: [
    QuestionSection(code: '1A', title: 'Derecho civil'),
    QuestionSection(code: '1B', title: 'Derecho mercantil'),
    QuestionSection(code: '1C', title: 'Derecho social'),
    QuestionSection(code: '1D', title: 'Derecho fiscal'),
    QuestionSection(code: '1E', title: 'Gestión comercial y financiera'),
    QuestionSection(code: '1F', title: 'Acceso al mercado'),
    QuestionSection(code: '1G', title: 'Normas técnicas y de explotación'),
    QuestionSection(code: '1H', title: 'Seguridad vial'),
  ],
  exams: [ExamSpecification(id: 'simulacro', questionCount: 30)],
  defaultExamPresets: ExamPreset.standardPresets,
  hasGlossary: true,
);
