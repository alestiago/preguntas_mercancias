import 'package:meta/meta.dart';
import 'package:equatable/equatable.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../launch/exam_origin.dart';

enum PracticeMode {
  standard,
  review,
  pending,
  exam,
  singleQuestion,

  /// The questions of a finished simulacro that were missed, until each is
  /// answered correctly in this session (plans/EXAM_HISTORY_PLAN.md, H05).
  mistakeReview,
}

/// Describes what ends a practice session.
enum PracticeCompletionPolicy {
  /// Reaching the final question restarts the current practice set.
  restartAtTerminalQuestion,

  /// Answering the final question permits completion. Earlier questions may
  /// remain unanswered and are preserved as such in the summary.
  finishAtTerminalQuestionAllowingSkipped,

  /// Completion occurs when no question remains eligible for the session.
  finishWhenEligibleQuestionsExhausted,
}

enum PracticeCompletionDestination { previousRoute, summary }

@immutable
final class PendingPracticeOptions extends Equatable {
  factory PendingPracticeOptions({
    int batchSize = 10,
    int loadThreshold = 5,
    int? initialQuestionCount,
    Map<String, int> initialQuestionCountsBySection = const {},
  }) {
    if (batchSize < 1) {
      throw RangeError.range(batchSize, 1, null, 'batchSize');
    }
    RangeError.checkNotNegative(loadThreshold, 'loadThreshold');
    if (initialQuestionCount != null) {
      RangeError.checkNotNegative(initialQuestionCount, 'initialQuestionCount');
    }
    if (initialQuestionCountsBySection.values.any((count) => count < 0)) {
      throw ArgumentError.value(
        initialQuestionCountsBySection,
        'initialQuestionCountsBySection',
        'Counts must not be negative.',
      );
    }
    if (initialQuestionCount != null &&
        initialQuestionCountsBySection.isNotEmpty &&
        initialQuestionCount !=
            initialQuestionCountsBySection.values.fold(
              0,
              (sum, count) => sum + count,
            )) {
      throw ArgumentError(
        'Pending question totals must match their section counts.',
      );
    }

    return PendingPracticeOptions._(
      batchSize: batchSize,
      loadThreshold: loadThreshold,
      initialQuestionCount: initialQuestionCount,
      initialQuestionCountsBySection: Map.unmodifiable(
        initialQuestionCountsBySection,
      ),
    );
  }

  const PendingPracticeOptions._({
    required this.batchSize,
    required this.loadThreshold,
    required this.initialQuestionCount,
    required this.initialQuestionCountsBySection,
  });

  final int batchSize;
  final int loadThreshold;

  /// Launch-time display metadata, not the session's current eligibility.
  final int? initialQuestionCount;

  /// Launch-time display metadata, not the session's current eligibility.
  final Map<String, int> initialQuestionCountsBySection;

  @override
  List<Object?> get props => [
    batchSize,
    loadThreshold,
    initialQuestionCount,
    initialQuestionCountsBySection,
  ];
}

@immutable
final class PracticeSessionConfiguration extends Equatable {
  const PracticeSessionConfiguration.standard({
    this.section,
    this.shuffleAnswers = true,
  }) : mode = PracticeMode.standard,
       exam = null,
       origin = null,
       pendingOptions = null;

  const PracticeSessionConfiguration.review({
    this.section,
    this.shuffleAnswers = true,
  }) : mode = PracticeMode.review,
       exam = null,
       origin = null,
       pendingOptions = null;

  factory PracticeSessionConfiguration.pending({
    String? section,
    bool shuffleAnswers = true,
    PendingPracticeOptions? options,
  }) {
    return PracticeSessionConfiguration._(
      mode: PracticeMode.pending,
      section: section,
      shuffleAnswers: shuffleAnswers,
      pendingOptions: options ?? PendingPracticeOptions(),
    );
  }

  const PracticeSessionConfiguration.exam({
    required ExamSpecification this.exam,
    ExamOrigin this.origin = const ExamOrigin.officialExam(),
    this.shuffleAnswers = true,
  }) : mode = PracticeMode.exam,
       section = null,
       pendingOptions = null;

  const PracticeSessionConfiguration.mistakeReview({this.shuffleAnswers = true})
    : mode = PracticeMode.mistakeReview,
      exam = null,
      origin = null,
      section = null,
      pendingOptions = null;

  const PracticeSessionConfiguration.singleQuestion({
    this.shuffleAnswers = true,
  }) : mode = PracticeMode.singleQuestion,
       exam = null,
       origin = null,
       section = null,
       pendingOptions = null;

  const PracticeSessionConfiguration._({
    required this.mode,
    required this.section,
    required this.shuffleAnswers,
    required this.pendingOptions,
  }) : exam = null,
       origin = null;

  final PracticeMode mode;

  /// The exam that a simulacro follows. Other modes have none.
  final ExamSpecification? exam;

  /// Where a simulacro's rules and questions came from. Other modes have
  /// none.
  final ExamOrigin? origin;

  /// The only section the session practices, or `null` for every section.
  /// It is chosen before the session starts and doesn't change during it.
  final String? section;
  final bool shuffleAnswers;
  final PendingPracticeOptions? pendingOptions;

  bool get allowsQuestionNavigation => mode == PracticeMode.exam;

  bool get showsElapsedTime => switch (exam?.timeLimit) {
    null => false,
    NoExamTimeLimit() => true,
  };

  /// Whether an answer shows right away if it was correct. When it doesn't,
  /// the results are only in the summary.
  bool get showsAnswerResults => switch (exam?.feedback) {
    null || ImmediateExamFeedback() => true,
    EndOfExamFeedback() => false,
  };

  /// Whether prompts link their glossary terms to their definitions. Outside
  /// a simulacro they always do.
  bool get showsTermDefinitions => switch (exam?.termDefinitions) {
    null || AvailableExamTermDefinitions() => true,
    HiddenExamTermDefinitions() => false,
  };

  ExamScoring get scoring => exam?.scoring ?? const PointsExamScoring();

  bool get showsExitAction => mode == PracticeMode.exam;

  /// Whether leaving asks what to do with the session, even before its first
  /// answer (ADR 0009).
  bool get confirmsExit => mode == PracticeMode.exam;

  bool get usesFilteredQuestionEligibility => switch (mode) {
    PracticeMode.review ||
    PracticeMode.pending ||
    PracticeMode.mistakeReview => true,
    PracticeMode.standard ||
    PracticeMode.exam ||
    PracticeMode.singleQuestion => false,
  };

  /// Whether a wrong answer reopens when its question comes round again, so
  /// it can be retried until it is right (ADR 0001).
  bool get reopensIncorrectAnswers => switch (mode) {
    PracticeMode.review || PracticeMode.mistakeReview => true,
    PracticeMode.standard ||
    PracticeMode.pending ||
    PracticeMode.exam ||
    PracticeMode.singleQuestion => false,
  };

  PracticeCompletionPolicy get completionPolicy => switch (mode) {
    PracticeMode.standard => PracticeCompletionPolicy.restartAtTerminalQuestion,
    PracticeMode.exam || PracticeMode.singleQuestion =>
      PracticeCompletionPolicy.finishAtTerminalQuestionAllowingSkipped,
    PracticeMode.review || PracticeMode.pending || PracticeMode.mistakeReview =>
      PracticeCompletionPolicy.finishWhenEligibleQuestionsExhausted,
  };

  PracticeCompletionDestination? get completionDestination => switch (mode) {
    PracticeMode.standard => null,
    PracticeMode.exam => PracticeCompletionDestination.summary,
    PracticeMode.review ||
    PracticeMode.pending ||
    PracticeMode.singleQuestion ||
    PracticeMode.mistakeReview => PracticeCompletionDestination.previousRoute,
  };

  @override
  List<Object?> get props => [
    mode,
    exam,
    origin,
    section,
    shuffleAnswers,
    pendingOptions,
  ];
}
