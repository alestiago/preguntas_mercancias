import 'package:quiz_questions/quiz_questions.dart';

// How an `ExamTermDefinitions` is stored. The codes are stored user data:
// never change them.

/// The stored code of [termDefinitions].
String examTermDefinitionsCode(ExamTermDefinitions termDefinitions) {
  return switch (termDefinitions) {
    AvailableExamTermDefinitions() => 'available',
    HiddenExamTermDefinitions() => 'hidden',
  };
}

/// The term definitions stored as [code]. Throws a [FormatException] for any
/// other.
ExamTermDefinitions examTermDefinitionsFromCode(String code) {
  return switch (code) {
    'available' => const AvailableExamTermDefinitions(),
    'hidden' => const HiddenExamTermDefinitions(),
    _ => throw FormatException('Unknown exam term definitions code.', code),
  };
}
