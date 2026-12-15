import 'package:quiz_questions/quiz_questions.dart';

/// The official hospital porter questions of the Servicio Canario de la Salud.
const scsCeladorQuestionBank = QuestionBankManifest(
  id: 'scs_celador',
  packageName: 'scs_celador_questions_bank',
  edition: 'celador_231228',
  // The list has no topics.
  sections: [QuestionSection(code: 'CEL', title: 'Celador/a')],
  // Otras Agrupaciones Profesionales, BOC 2022/255, base novena.
  exams: [
    ExamSpecification(
      id: 'simulacro',
      questionCount: 50,
      scoring: PointsExamScoring(correctPoints: 60 / 50),
    ),
  ],
  defaultExamPresets: ExamPreset.standardPresets,
  hasGlossary: true,
);
