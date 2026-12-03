import 'package:quiz_questions/quiz_questions.dart';

// How an `ExamFeedback` is stored. The codes are stored user data: never
// change them.

/// The stored code of [feedback].
String examFeedbackCode(ExamFeedback feedback) {
  return switch (feedback) {
    ImmediateExamFeedback() => 'immediate',
    EndOfExamFeedback() => 'endOfExam',
  };
}

/// The feedback stored as [code]. Throws a [FormatException] for any other.
ExamFeedback examFeedbackFromCode(String code) {
  return switch (code) {
    'immediate' => const ImmediateExamFeedback(),
    'endOfExam' => const EndOfExamFeedback(),
    _ => throw FormatException('Unknown exam feedback code.', code),
  };
}
