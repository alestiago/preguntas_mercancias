import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  test('has no limit or penalty by default', () {
    const exam = ExamSpecification(id: 'exam', questionCount: 30);

    expect(exam.draw, const BalancedBySectionExamDraw());
    expect(exam.timeLimit, const NoExamTimeLimit());
    expect(exam.scoring, const PointsExamScoring());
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

  test('hides the definitions of terms by default, as a real exam does', () {
    const exam = ExamSpecification(id: 'exam', questionCount: 30);

    expect(exam.termDefinitions, const HiddenExamTermDefinitions());
    expect(
      exam,
      isNot(
        const ExamSpecification(
          id: 'exam',
          questionCount: 30,
          termDefinitions: AvailableExamTermDefinitions(),
        ),
      ),
    );
  });

  test('compares by value', () {
    const exam = ExamSpecification(id: 'exam', questionCount: 30);

    expect(exam, const ExamSpecification(id: 'exam', questionCount: 30));
    expect(exam, isNot(const ExamSpecification(id: 'exam', questionCount: 40)));
  });

  group(PointsExamScoring, () {
    test('counts correct answers by default', () {
      const scoring = PointsExamScoring();

      expect(
        scoring.points(
          correctCount: 15,
          incorrectCount: 10,
          unansweredCount: 5,
        ),
        15,
      );
      expect(scoring.maxPoints(30), 30);
      expect(
        scoring.scoreRatio(
          correctCount: 15,
          incorrectCount: 10,
          unansweredCount: 5,
        ),
        0.5,
      );
    });

    test('adds the points of each kind of answer', () {
      const scoring = PointsExamScoring(
        correctPoints: 1,
        incorrectPoints: -0.25,
        unansweredPoints: -0.1,
      );

      expect(
        scoring.points(correctCount: 30, incorrectCount: 7, unansweredCount: 3),
        27.95,
      );
      expect(scoring.maxPoints(40), 40);
      expect(
        scoring.scoreRatio(
          correctCount: 30,
          incorrectCount: 7,
          unansweredCount: 3,
        ),
        closeTo(0.69875, 1e-9),
      );
    });

    test('keeps decimal points free of rounding errors', () {
      const scoring = PointsExamScoring(incorrectPoints: -0.1);

      expect(
        scoring.points(correctCount: 0, incorrectCount: 3, unansweredCount: 0),
        -0.3,
      );
    });

    test('may score below zero, but its ratio stops at zero', () {
      const scoring = PointsExamScoring(incorrectPoints: -1);
      const counts = (correct: 2, incorrect: 5, unanswered: 0);

      expect(
        scoring.points(
          correctCount: counts.correct,
          incorrectCount: counts.incorrect,
          unansweredCount: counts.unanswered,
        ),
        -3,
      );
      expect(
        scoring.scoreRatio(
          correctCount: counts.correct,
          incorrectCount: counts.incorrect,
          unansweredCount: counts.unanswered,
        ),
        0,
      );
    });

    test('scores an exam without questions as zero', () {
      expect(
        const PointsExamScoring().scoreRatio(
          correctCount: 0,
          incorrectCount: 0,
          unansweredCount: 0,
        ),
        0,
      );
    });

    test('rejects points of the wrong sign', () {
      expect(
        () => PointsExamScoring(correctPoints: 0),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => PointsExamScoring(incorrectPoints: 0.5),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => PointsExamScoring(unansweredPoints: 0.5),
        throwsA(isA<AssertionError>()),
      );
    });

    test('compares by value', () {
      expect(
        const PointsExamScoring(),
        const PointsExamScoring(correctPoints: 1),
      );
      expect(
        const PointsExamScoring(),
        isNot(const PointsExamScoring(incorrectPoints: -0.25)),
      );
    });
  });
}
