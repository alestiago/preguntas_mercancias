import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'practice_summary.dart';

/// Saved exams, converted to and from [PracticeSummary].
extension PracticeSummaryExamResult on PracticeSummary {
  /// The record that saves this summary as the result of the exam [examId],
  /// with a copy of the [settings] it followed.
  ExamResultRecord toExamResultRecord({
    required int examSessionId,
    required String examId,
    required ExamResultSettings settings,
    required DateTime startedAt,
    required DateTime finishedAt,
  }) {
    return ExamResultRecord(
      id: examSessionId,
      examId: examId,
      settings: settings,
      startedAt: startedAt,
      finishedAt: finishedAt,
      elapsedTime: elapsedTime,
      correctCount: correctQuestionCount,
      incorrectCount: incorrectQuestionCount,
      unansweredCount: unansweredQuestionCount,
      scoreRatio: scoreRatio,
    );
  }

  /// This summary's questions, in the order they were asked.
  List<ExamResultQuestionRecord> toExamResultQuestionRecords() {
    return [
      for (final question in questions)
        ExamResultQuestionRecord(
          questionCode: question.questionCode,
          section: question.section,
          selectedOption: question.selectedOption,
          correctOption: question.correctOption,
        ),
    ];
  }
}

/// The summary of a saved exam, with the score it had when it finished.
///
/// Questions are looked up in [questionsByCode]. One that is no longer there
/// keeps its saved result, without its text.
PracticeSummary practiceSummaryFromExamResult(
  ExamResultRecord result,
  List<ExamResultQuestionRecord> questions, {
  required Map<String, Question> questionsByCode,
}) {
  return PracticeSummary(
    questions: [
      for (final question in questions)
        PracticeSummaryQuestion(
          questionCode: question.questionCode,
          section: question.section,
          correctOption: question.correctOption,
          selectedOption: question.selectedOption,
          question: questionsByCode[question.questionCode],
        ),
    ],
    elapsedTime: result.elapsedTime,
    scoreRatio: result.scoreRatio,
    scoring: result.settings.scoring,
  );
}
