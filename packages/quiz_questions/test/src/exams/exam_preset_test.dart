import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  const preset = ExamPreset(
    id: 'quick',
    name: 'Repaso rápido',
    questionCount: 10,
    feedback: ImmediateExamFeedback(),
  );

  test('becomes an exam with its id, question count and feedback', () {
    expect(
      preset.toExamSpecification(),
      const ExamSpecification(
        id: 'quick',
        questionCount: 10,
        feedback: ImmediateExamFeedback(),
        termDefinitions: AvailableExamTermDefinitions(),
      ),
    );
  });

  test('keeps the other exam rules at their defaults', () {
    final exam = preset.toExamSpecification();

    expect(exam.draw, const BalancedBySectionExamDraw());
    expect(exam.timeLimit, const NoExamTimeLimit());
    expect(exam.scoring, const PointsExamScoring());
  });

  test('shows the results at the end by default', () {
    const preset = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

    expect(preset.feedback, const EndOfExamFeedback());
  });

  test('keeps the definitions of terms by default, unlike the exam', () {
    const preset = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

    expect(preset.termDefinitions, const AvailableExamTermDefinitions());
  });

  test('copies with new settings but the same id', () {
    final edited = preset.copyWith(
      name: 'Rápido',
      questionCount: 15,
      feedback: const EndOfExamFeedback(),
    );

    expect(
      edited,
      const ExamPreset(id: 'quick', name: 'Rápido', questionCount: 15),
    );
    expect(preset.copyWith(), preset);
  });

  test('passes its scoring, draw and term definitions to its exam', () {
    const scoring = PointsExamScoring(incorrectPoints: -0.25);
    final edited = preset.copyWith(
      scoring: scoring,
      draw: const MistakesFirstExamDraw(),
      termDefinitions: const HiddenExamTermDefinitions(),
    );

    final exam = edited.toExamSpecification();

    expect(exam.scoring, scoring);
    expect(exam.draw, const MistakesFirstExamDraw());
    expect(exam.termDefinitions, const HiddenExamTermDefinitions());
    expect(edited, isNot(preset));
  });
}
