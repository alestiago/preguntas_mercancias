import 'package:flutter/widgets.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

const testExam = ExamSpecification(id: 'simulacro', questionCount: 30);

/// A bank that belongs to no product.
const testQuestionBank = QuestionBankManifest(
  id: 'test',
  packageName: 'test',
  edition: 'test',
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
  exams: [testExam],
);

final testTheme = UiKitThemeData(
  colors: UiKitColors.fromAccent(const Color(0xFF136F63)),
);

final testConfiguration = buildTestConfiguration();

QuizAppConfiguration buildTestConfiguration({
  QuestionBankManifest questionBank = testQuestionBank,
  String? questionCredits,
  List<StudyTip> studyTips = const [],
}) {
  return QuizAppConfiguration(
    title: (_) => 'Preguntas de prueba',
    theme: testTheme,
    questionBank: questionBank,
    storageName: 'test',
    questionCredits: questionCredits == null ? null : (_) => questionCredits,
    onboarding: (_) => const OnboardingContent(
      steps: [
        OnboardingStep(title: 'Bienvenida', body: 'Primer paso'),
        OnboardingStep(title: 'Practica', body: 'Segundo paso'),
      ],
    ),
    studyTips: (_) => studyTips,
  );
}
