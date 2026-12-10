import 'package:quiz_questions/quiz_questions.dart';

// How an `ExamDraw` is stored. The codes are stored user data: never change
// them.

/// The stored code of [draw].
String examDrawCode(ExamDraw draw) {
  return switch (draw) {
    BalancedBySectionExamDraw() => 'balancedBySection',
    UnansweredFirstExamDraw() => 'unansweredFirst',
    MistakesFirstExamDraw() => 'mistakesFirst',
  };
}

/// The draw stored as [code]. Throws a [FormatException] for any other.
ExamDraw examDrawFromCode(String code) {
  return switch (code) {
    'balancedBySection' => const BalancedBySectionExamDraw(),
    'unansweredFirst' => const UnansweredFirstExamDraw(),
    'mistakesFirst' => const MistakesFirstExamDraw(),
    _ => throw FormatException('Unknown exam draw code.', code),
  };
}
