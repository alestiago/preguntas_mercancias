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
      ),
    );
  });

  test('keeps the other exam rules at their defaults', () {
    final exam = preset.toExamSpecification();

    expect(exam.draw, const BalancedBySectionExamDraw());
    expect(exam.timeLimit, const NoExamTimeLimit());
    expect(exam.scoring, const CountCorrectExamScoring());
  });

  test('shows the results at the end by default', () {
    const preset = ExamPreset(id: 'long', name: 'Largo', questionCount: 60);

    expect(preset.feedback, const EndOfExamFeedback());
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
}
