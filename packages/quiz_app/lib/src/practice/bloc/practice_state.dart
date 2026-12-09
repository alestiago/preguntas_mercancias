part of 'practice_bloc.dart';

enum PracticePrimaryAction { next, finish, restart }

enum PracticeExitPolicy { allow, confirm, blocked }

@immutable
sealed class PendingBatchState extends Equatable {
  const PendingBatchState();

  @override
  List<Object?> get props => const [];
}

final class PendingBatchReady extends PendingBatchState {
  const PendingBatchReady();
}

final class PendingBatchLoading extends PendingBatchState {
  const PendingBatchLoading();
}

final class PendingBatchFailure extends PendingBatchState {
  const PendingBatchFailure(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

final class PendingBatchExhausted extends PendingBatchState {
  const PendingBatchExhausted();
}

@immutable
sealed class PracticeState extends Equatable {
  const PracticeState({
    required this.configuration,
    this.progressSnapshot = const QuestionProgressSnapshot.empty(),
  });

  final PracticeSessionConfiguration configuration;
  final QuestionProgressSnapshot progressSnapshot;

  SessionAnswers get answers => const SessionAnswers.empty();

  int get correctAttemptCount => answers.correctAttemptCount;

  int get incorrectAttemptCount => answers.incorrectAttemptCount;

  int get totalAttemptCount => answers.totalAttemptCount;

  PracticeMode get mode => configuration.mode;

  /// The only section the session practices, or null for every section.
  String? get section => configuration.section;

  bool get isQuestionDrawerNavigationEnabled =>
      this is PracticeLoaded && configuration.allowsQuestionNavigation;

  PracticeExitPolicy get exitPolicy {
    final state = this;
    if (state is! PracticeLoaded) {
      return PracticeExitPolicy.allow;
    }
    if (state.isRecordingAnswer) {
      return PracticeExitPolicy.blocked;
    }
    if (configuration.confirmsExitAfterAnswer && state.answers.hasSelections) {
      return PracticeExitPolicy.confirm;
    }
    return PracticeExitPolicy.allow;
  }

  @override
  List<Object?> get props => [configuration, progressSnapshot];
}

final class PracticeLoading extends PracticeState {
  const PracticeLoading({required super.configuration});

  @override
  List<Object?> get props => [...super.props];
}

final class PracticeLoadFailure extends PracticeState {
  const PracticeLoadFailure({
    required super.configuration,
    required this.error,
  });

  final Object error;

  @override
  List<Object?> get props => [...super.props, error];
}

final class PracticeLoaded extends PracticeState {
  const PracticeLoaded({
    required super.configuration,
    required this.practiceSession,
    this.isRecordingAnswer = false,
    this.pendingBatchState = const PendingBatchExhausted(),
    this.summary,
    this.examResult,
    this.examResultSaveFailed = false,
    super.progressSnapshot,
  });

  final PracticeSession practiceSession;
  final bool isRecordingAnswer;
  final PendingBatchState pendingBatchState;

  /// The frozen result, once a session that ends with a summary has finished.
  /// Null until then, and always null for other sessions.
  final PracticeSummary? summary;

  /// The record of a finished simulacro, with the copy of its settings, even
  /// when saving it failed. Null until then, and always null for other
  /// sessions.
  final ExamResultRecord? examResult;

  /// Whether saving the finished simulacro to the history failed. The summary
  /// still shows.
  final bool examResultSaveFailed;

  List<Question> get questions => practiceSession.questions.questions;

  Map<String, QuestionAnswerPresentation>
  get answerPresentationsByQuestionCode =>
      practiceSession.questions.presentationsByQuestionCode;

  int get currentIndex => practiceSession.currentIndex;

  Map<String, QuestionOption> get selectedOptionsByQuestionCode =>
      answers.selectedOptionsByQuestionCode;

  @override
  SessionAnswers get answers => practiceSession.answers;

  QuestionOption? get selectedOption => practiceSession.selectedOption;

  QuestionAnswerPresentation get currentAnswerPresentation =>
      practiceSession.currentAnswerPresentation;

  SessionQuestionStatus sessionStatusFor(Question question) {
    return practiceQuestionPolicy.sessionStatusFor(
      question,
      answers.selectedOptionFor(question),
    );
  }

  bool get answered =>
      sessionStatusFor(currentQuestion) != SessionQuestionStatus.unanswered;

  bool get isLastQuestion => currentIndex == questions.length - 1;

  PracticeCompletionPolicy get completionPolicy =>
      configuration.completionPolicy;

  bool get isFilteredPracticeMode =>
      configuration.usesFilteredQuestionEligibility;

  List<Question> get remainingFilteredQuestions {
    if (!isFilteredPracticeMode) {
      return questions;
    }

    return practiceQuestionPolicy.selectEligible(
      questions: questions,
      mode: mode,
      progressSnapshot: progressSnapshot,
      sessionAnswers: answers,
    );
  }

  bool get isFilteredPracticeComplete {
    if (!isFilteredPracticeMode || remainingFilteredQuestions.isNotEmpty) {
      return false;
    }
    return configuration.pendingOptions == null ||
        pendingBatchState is PendingBatchExhausted;
  }

  bool get isAwaitingPendingBatch =>
      configuration.pendingOptions != null &&
      remainingFilteredQuestions.isEmpty &&
      pendingBatchState is! PendingBatchExhausted;

  PracticePrimaryAction get primaryAction {
    return switch (completionPolicy) {
      PracticeCompletionPolicy.finishWhenEligibleQuestionsExhausted =>
        isFilteredPracticeComplete
            ? PracticePrimaryAction.finish
            : PracticePrimaryAction.next,
      PracticeCompletionPolicy.finishAtTerminalQuestionAllowingSkipped =>
        isLastQuestion
            ? PracticePrimaryAction.finish
            : PracticePrimaryAction.next,
      PracticeCompletionPolicy.restartAtTerminalQuestion =>
        isLastQuestion
            ? PracticePrimaryAction.restart
            : PracticePrimaryAction.next,
    };
  }

  // Moving to another question stays enabled while the answer is saved: the
  // bloc ignores it until the write ends. Disabling it would make the button
  // flicker off and on with every answer. Finishing and restarting wait for
  // the write, but they are disabled before the answer anyway.
  bool get isPrimaryActionEnabled {
    if (isAwaitingPendingBatch) {
      return false;
    }
    return switch (primaryAction) {
      PracticePrimaryAction.next => true,
      PracticePrimaryAction.finish ||
      PracticePrimaryAction.restart => answered && !isRecordingAnswer,
    };
  }

  bool get isPreviousActionEnabled => currentIndex > 0;

  double get progress =>
      questions.isEmpty ? 0 : (currentIndex + 1) / questions.length;

  Question get currentQuestion => practiceSession.currentQuestion;

  PracticeLoaded copyWith({
    PracticeSession? practiceSession,
    bool? isRecordingAnswer,
    PendingBatchState? pendingBatchState,
    QuestionProgressSnapshot? progressSnapshot,
    PracticeSummary? summary,
    ExamResultRecord? examResult,
    bool? examResultSaveFailed,
  }) {
    return PracticeLoaded(
      configuration: configuration,
      practiceSession: practiceSession ?? this.practiceSession,
      isRecordingAnswer: isRecordingAnswer ?? this.isRecordingAnswer,
      pendingBatchState: pendingBatchState ?? this.pendingBatchState,
      summary: summary ?? this.summary,
      examResult: examResult ?? this.examResult,
      examResultSaveFailed: examResultSaveFailed ?? this.examResultSaveFailed,
      progressSnapshot: progressSnapshot ?? this.progressSnapshot,
    );
  }

  PracticeLoaded restart() {
    return copyWith(practiceSession: practiceSession.restart());
  }

  @override
  List<Object?> get props => [
    ...super.props,
    practiceSession,
    isRecordingAnswer,
    pendingBatchState,
    summary,
    examResult,
    examResultSaveFailed,
  ];
}
