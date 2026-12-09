import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/summary/practice_summary_exam_result.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  final [first, second, third, ...] = QuizAppFixtures.simulacroQuestions();
  final summary = PracticeSummary(
    questions: [
      PracticeSummaryQuestion.of(first, selectedOption: first.correctOption),
      PracticeSummaryQuestion.of(
        second,
        selectedOption: QuizAppFixtures.wrongOptionFor(second),
      ),
      PracticeSummaryQuestion.of(third, selectedOption: null),
    ],
    elapsedTime: const Duration(minutes: 3),
    scoreRatio: 1 / 3,
  );

  test('a saved summary rebuilds into the same summary', () {
    final result = summary.toExamResultRecord(
      examSessionId: 7,
      examId: QuizAppFixtures.exam.id,
      settings: ExamResultSettings.officialExam(QuizAppFixtures.exam),
      startedAt: DateTime(2026, 12, 2, 18),
      finishedAt: DateTime(2026, 12, 2, 18, 3),
    );

    expect(result.correctCount, 1);
    expect(result.incorrectCount, 1);
    expect(result.unansweredCount, 1);
    expect(
      practiceSummaryFromExamResult(
        result,
        summary.toExamResultQuestionRecords(),
        questionsByCode: QuestionCatalog([first, second, third]).byCode,
      ),
      summary,
    );
  });

  test('a question no longer in the bank keeps its saved result', () {
    final result = summary.toExamResultRecord(
      examSessionId: 7,
      examId: QuizAppFixtures.exam.id,
      settings: ExamResultSettings.officialExam(QuizAppFixtures.exam),
      startedAt: DateTime(2026, 12, 2, 18),
      finishedAt: DateTime(2026, 12, 2, 18, 3),
    );

    final rebuilt = practiceSummaryFromExamResult(
      result,
      summary.toExamResultQuestionRecords(),
      questionsByCode: QuestionCatalog([second, third]).byCode,
    );

    expect(rebuilt.questions.first.question, isNull);
    expect(rebuilt.questions.first.isCorrect, isTrue);
    expect(rebuilt.correctQuestionCount, 1);
  });
}
