import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  test('has no limit or penalty by default', () {
    const exam = ExamSpecification(id: 'exam', questionCount: 30);

    expect(exam.draw, const BalancedBySectionExamDraw());
    expect(exam.timeLimit, const NoExamTimeLimit());
    expect(exam.scoring, const CountCorrectExamScoring());
  });

  test('shows the results at the end by default, as a real exam does', () {
    const exam = ExamSpecification(id: 'exam', questionCount: 30);

    expect(exam.feedback, const EndOfExamFeedback());
    expect(
      exam,
      isNot(
        const ExamSpecification(
          id: 'exam',
          questionCount: 30,
          feedback: ImmediateExamFeedback(),
        ),
      ),
    );
  });

  test('compares by value', () {
    const exam = ExamSpecification(id: 'exam', questionCount: 30);

    expect(exam, const ExamSpecification(id: 'exam', questionCount: 30));
    expect(exam, isNot(const ExamSpecification(id: 'exam', questionCount: 40)));
  });

  test('counting correct answers ignores the others', () {
    const scoring = CountCorrectExamScoring();

    expect(
      scoring.scoreRatio(
        correctCount: 15,
        incorrectCount: 10,
        unansweredCount: 5,
      ),
      0.5,
    );
    expect(
      scoring.scoreRatio(
        correctCount: 0,
        incorrectCount: 0,
        unansweredCount: 0,
      ),
      0,
    );
  });
}
