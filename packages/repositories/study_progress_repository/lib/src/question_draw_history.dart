import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'question_progress_snapshot.dart';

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

  /// How many of [catalog]'s questions each draw favors. Progress of a
  /// question no longer in the bank doesn't count.
  ExamDrawCounts drawCountsIn(QuestionCatalog catalog) {
    final codes = {for (final question in catalog.questions) question.code};
    return ExamDrawCounts(
      all: codes.length,
      unanswered: codes.difference(answeredCodes).length,
      mistakes: codes.intersection(mistakeCodes).length,
    );
  }
}

/// How many questions each draw of a preset favors: every question, the
/// unanswered ones, and the mistakes still to fix.
final class ExamDrawCounts extends Equatable {
  const ExamDrawCounts({
    required this.all,
    required this.unanswered,
    required this.mistakes,
  });

  final int all;
  final int unanswered;
  final int mistakes;

  /// The count of the questions [draw] favors.
  int of(ExamDraw draw) => switch (draw) {
    BalancedBySectionExamDraw() => all,
    UnansweredFirstExamDraw() => unanswered,
    MistakesFirstExamDraw() => mistakes,
  };

  @override
  List<Object?> get props => [all, unanswered, mistakes];
}
