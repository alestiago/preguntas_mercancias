part of 'quiz_app_fixtures.dart';

Future<ExamResultRecord> _saveExamResult(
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
          1 => _wrongOptionFor(question),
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
