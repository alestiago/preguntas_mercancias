part of 'quiz_app_fixtures.dart';

const _exam = ExamSpecification(id: 'simulacro', questionCount: 30);

const _questionBank = QuestionBankManifest(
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
  exams: [_exam],
);

final _theme = UiKitThemeData(
  colors: UiKitColors.fromAccent(const Color(0xFF136F63)),
);

QuizAppConfiguration _buildConfiguration({
  QuestionBankManifest questionBank = _questionBank,
  String? questionCredits,
  List<StudyTip> studyTips = const [],
}) {
  return QuizAppConfiguration(
    title: (_) => 'Preguntas de prueba',
    theme: _theme,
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
