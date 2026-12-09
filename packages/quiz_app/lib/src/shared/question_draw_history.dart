import 'package:quiz_persistence/quiz_persistence.dart';

/// What a simulacro's draw favors, read from the progress (ADR 0008).
extension QuestionDrawHistory on QuestionProgressSnapshot {
  /// The questions answered at least once.
  Set<String> get answeredCodes => byQuestionCode.keys.toSet();

  /// The mistakes still to fix: questions whose last answer was wrong, that
  /// is, failed and not answered correctly since.
  Set<String> get mistakeCodes => {
    for (final progress in byQuestionCode.values)
      if (!progress.lastAnswerWasCorrect) progress.questionCode,
  };
}
