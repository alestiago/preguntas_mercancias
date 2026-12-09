import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'question_fixtures.dart';

/// Saves a finished exam of [questions] in [store], as the app does when a
/// simulacro finishes: the first question answered correctly, the second one
/// wrongly, and the rest left unanswered.
///
/// Its id is [startedAt] in microseconds since epoch, like the app's. Without
/// [settings], it was the bank's own exam, with results at the end. Its score
/// follows the scoring of its settings.
Future<ExamResultRecord> saveExamResult(
  QuestionProgressStore store, {
  required List<Question> questions,
  required String examId,
  required DateTime startedAt,
  Duration elapsedTime = const Duration(minutes: 24, seconds: 13),
  ExamResultSettings? settings,
}) async {
  final records = [
    for (final (index, question) in questions.indexed)
      ExamResultQuestionRecord(
        questionCode: question.code,
        section: question.section,
        selectedOption: switch (index) {
          0 => question.correctOption,
          1 => wrongOptionFor(question),
          _ => null,
        },
        correctOption: question.correctOption,
      ),
  ];
  final correctCount = records.where((record) => record.isCorrect).length;
  final unansweredCount = records.where((record) => !record.isAnswered).length;
  final incorrectCount = records.length - correctCount - unansweredCount;
  final resultSettings =
      settings ??
      ExamResultSettings(
        questionCount: questions.length,
        feedback: const EndOfExamFeedback(),
      );
  final result = ExamResultRecord(
    id: startedAt.microsecondsSinceEpoch,
    examId: examId,
    settings: resultSettings,
    startedAt: startedAt,
    finishedAt: startedAt.add(elapsedTime),
    elapsedTime: elapsedTime,
    correctCount: correctCount,
    incorrectCount: incorrectCount,
    unansweredCount: unansweredCount,
    scoreRatio: resultSettings.scoring.scoreRatio(
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
    ),
  );
  await store.recordExamResult(result, questions: records);
  return result;
}
