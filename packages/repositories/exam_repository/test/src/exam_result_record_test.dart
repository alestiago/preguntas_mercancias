import 'package:flutter_test/flutter_test.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  ExamResultRecord result(ExamResultSettings settings, {double ratio = 0}) {
    return ExamResultRecord(
      id: 1,
      examId: 'custom-1',
      settings: settings,
      startedAt: DateTime(2026, 12, 9, 10),
      finishedAt: DateTime(2026, 12, 9, 10, 20),
      elapsedTime: const Duration(minutes: 20),
      correctCount: 2,
      incorrectCount: 6,
      unansweredCount: 2,
      scoreRatio: ratio,
    );
  }

  test('scores its counts with the scoring its settings kept', () {
    final penalized = result(
      const ExamResultSettings(
        presetName: 'Con penalización',
        questionCount: 10,
        feedback: EndOfExamFeedback(),
        scoring: PointsExamScoring(incorrectPoints: -0.5),
      ),
    );

    // Its mistakes cost more than its correct answers gave, but its ratio
    // stays at 0.
    expect((penalized.points, penalized.maxPoints), (-1.0, 10.0));
    expect(penalized.scoreRatio, 0);
  });

  test('counts correct answers when its settings kept no other scoring', () {
    final counted = result(
      const ExamResultSettings(
        questionCount: 10,
        feedback: EndOfExamFeedback(),
      ),
      ratio: 0.2,
    );

    expect((counted.points, counted.maxPoints), (2.0, 10.0));
  });

  test("the official exam's settings keep its scoring, draw and term "
      'definitions', () {
    const exam = ExamSpecification(
      id: 'simulacro',
      questionCount: 30,
      scoring: PointsExamScoring(incorrectPoints: -0.25),
    );

    final settings = ExamResultSettings.officialExam(exam);

    expect(settings.scoring, exam.scoring);
    expect(settings.draw, exam.draw);
    expect(settings.termDefinitions, const HiddenExamTermDefinitions());
    expect(settings.isOfficialExam, isTrue);
  });
}
