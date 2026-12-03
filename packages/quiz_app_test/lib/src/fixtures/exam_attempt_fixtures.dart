import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

/// A simulacro of [questions] in progress, as the app saves it (ADR 0009).
///
/// The first [answeredCount] questions are answered with their correct
/// option, and each question shows its answers in source order unless
/// [answerOrders] gives another, by question code.
ExamAttemptRecord buildExamAttempt(
  List<Question> questions, {
  int id = 1764751200000000,
  String examId = 'simulacro',
  ExamResultSettings? settings,
  int answeredCount = 0,
  int currentPosition = 0,
  Duration elapsedTime = const Duration(minutes: 8, seconds: 41),
  Map<String, List<QuestionOption>> answerOrders = const {},
}) {
  final startedAt = DateTime.fromMicrosecondsSinceEpoch(id);
  return ExamAttemptRecord(
    id: id,
    examId: examId,
    settings:
        settings ??
        ExamResultSettings(
          questionCount: questions.length,
          feedback: const EndOfExamFeedback(),
        ),
    startedAt: startedAt,
    updatedAt: startedAt.add(elapsedTime),
    elapsedTime: elapsedTime,
    currentPosition: currentPosition,
    questions: [
      for (final (index, question) in questions.indexed)
        ExamAttemptQuestionRecord(
          questionCode: question.code,
          section: question.section,
          answerOrder:
              answerOrders[question.code] ??
              [for (final answer in question.answers) answer.option],
          selectedOption: index < answeredCount ? question.correctOption : null,
        ),
    ],
  );
}
