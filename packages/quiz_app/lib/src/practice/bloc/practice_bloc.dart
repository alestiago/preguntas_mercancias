import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../launch/practice_launch.dart';
import '../launch/exam_origin.dart';
import '../session/practice_question_policy.dart';
import '../session/practice_session.dart';
import '../session/practice_session_clock.dart';
import '../session/practice_session_configuration.dart';
import '../session/question_answer_presentation.dart';
import '../session/session_answers.dart';
import '../session/session_question_source.dart';
import '../session/session_questions.dart';
import '../summary/practice_summary_exam_result.dart';
import '../summary/practice_summary.dart';

part 'practice_event.dart';
part 'practice_state.dart';

class PracticeBloc extends Bloc<PracticeEvent, PracticeState> {
  PracticeBloc({
    required this.launch,
    required this.questionProgressStore,
    PracticeSessionClock? sessionClock,
    DateTime Function()? now,
    Random? answerShuffleRandom,
  }) : sessionClock = sessionClock ?? StopwatchPracticeSessionClock(),
       _now = now ?? DateTime.now,
       _startedAt = launch.resumedAttempt?.startedAt ?? (now ?? DateTime.now)(),
       _answerShuffleRandom = answerShuffleRandom ?? Random(),
       super(
         PracticeLoading(
           selectedSection: launch.configuration.initialSection,
           configuration: launch.configuration,
         ),
       ) {
    on<PracticeLoadRequested>(_onLoadRequested, transformer: restartable());
    on<AnswerPressed>(_onAnswerPressed, transformer: droppable());
    on<PendingBatchLoadRequested>(
      _onPendingBatchLoadRequested,
      transformer: concurrent(),
    );
    on<NextQuestionPressed>(_onNextQuestionPressed);
    on<PreviousQuestionPressed>(_onPreviousQuestionPressed);
    on<QuestionNavigationPressed>(_onQuestionNavigationPressed);
    on<PracticeFinishRequested>(_onFinishRequested, transformer: droppable());
  }

  final PracticeLaunch launch;
  final QuestionProgressStore questionProgressStore;

  /// Measures the session. The live timer and the summary both read it, so
  /// they always agree.
  final PracticeSessionClock sessionClock;
  final DateTime Function() _now;
  final DateTime _startedAt;
  final Random _answerShuffleRandom;
  final _sessions = LoadGeneration();

  PracticeSessionConfiguration get configuration => launch.configuration;

  SessionQuestionSource get questionSource => launch.source;

  /// Identifies a simulacro's answers, its saved attempt and its result: its
  /// start time in microseconds since epoch, kept when it continues after a
  /// pause. Only one simulacro runs at a time on a device, so it is unique.
  /// Null outside a simulacro.
  int? get examSessionId => configuration.exam == null
      ? null
      : launch.resumedAttempt?.id ?? _startedAt.microsecondsSinceEpoch;

  /// Whether the user discarded this simulacro, so nothing saves it again.
  var _examAttemptDiscarded = false;

  Future<void> _onLoadRequested(
    PracticeLoadRequested event,
    Emitter<PracticeState> emit,
  ) {
    final selectedSection = switch (event) {
      SectionSelected(:final section) => section,
      PracticeStarted() || RetryPressed() => state.selectedSection,
    };
    // Re-selecting the active section is intentionally a no-op: reloading it
    // would discard the current session's navigation and answer presentation.
    if (event is SectionSelected && state.selectedSection == selectedSection) {
      return Future.value();
    }

    final generation = _sessions.start();
    return _load(emit, selectedSection, generation);
  }

  Future<void> _onAnswerPressed(
    AnswerPressed event,
    Emitter<PracticeState> emit,
  ) async {
    final currentState = state;
    // Only the first selection for an open question is an attempt. The
    // droppable transformer and this state guard prevent duplicate writes.
    if (currentState is! PracticeLoaded || currentState.answered) {
      return;
    }

    final generation = _sessions.current;
    final question = currentState.currentQuestion;
    final answeredState = currentState.copyWith(
      practiceSession: currentState.practiceSession.recordSelection(
        event.option,
      ),
      isRecordingAnswer: true,
    );

    emit(answeredState);

    try {
      await questionProgressStore.recordAnswer(
        QuestionAnswerRecord(
          questionCode: question.code,
          section: question.section,
          selectedOption: event.option,
          correctOption: question.correctOption,
          examSessionId: examSessionId,
        ),
        // A simulacro is saved with each answer, so it can continue later.
        examAttempt: _examAttemptOf(answeredState),
      );
      if (!_isCurrentSession(generation, emit)) {
        return;
      }

      final progressSnapshot = await questionProgressStore.loadSnapshot();
      final recorded = _updateLoaded(
        generation,
        emit,
        (latest) => latest.copyWith(
          progressSnapshot: progressSnapshot,
          isRecordingAnswer: false,
        ),
      );
      if (!recorded) {
        return;
      }
    } catch (error, stackTrace) {
      _updateLoaded(
        generation,
        emit,
        (latest) => latest.copyWith(isRecordingAnswer: false),
      );
      addError(error, stackTrace);
      return;
    }

    add(_PendingRefillRequested(generation));
  }

  Future<void> _onPendingBatchLoadRequested(
    PendingBatchLoadRequested event,
    Emitter<PracticeState> emit,
  ) async {
    final generation = switch (event) {
      _PendingRefillRequested(:final sessionGeneration) => sessionGeneration,
      PendingBatchRetried() => _sessions.current,
    };
    if (!_isCurrentSession(generation, emit)) {
      return;
    }
    final currentState = state;
    if (currentState is! PracticeLoaded) {
      return;
    }
    if (event is PendingBatchRetried &&
        currentState.pendingBatchState is! PendingBatchFailure) {
      return;
    }

    await _loadMorePendingQuestionsIfNeeded(currentState, generation, emit);
  }

  Future<void> _loadMorePendingQuestionsIfNeeded(
    PracticeLoaded currentState,
    int generation,
    Emitter<PracticeState> emit,
  ) async {
    final pendingOptions = configuration.pendingOptions;
    // Refill requests are advisory. Ignore them until pending mode reaches its
    // threshold, and while a load or terminal exhaustion is already known.
    if (pendingOptions == null ||
        currentState.pendingBatchState is PendingBatchExhausted ||
        currentState.pendingBatchState is PendingBatchLoading ||
        currentState.remainingFilteredQuestions.length >
            pendingOptions.loadThreshold) {
      return;
    }

    emit(currentState.copyWith(pendingBatchState: const PendingBatchLoading()));

    final loadedQuestionCodes = currentState.questions
        .map((question) => question.code)
        .toSet();
    final SessionQuestionBatch batch;
    try {
      batch = await questionSource.load(
        SessionQuestionRequest(
          section: currentState.selectedSection,
          excludedQuestionCodes: loadedQuestionCodes,
          progressSnapshot: currentState.progressSnapshot,
          requestedSize: pendingOptions.batchSize,
        ),
      );
    } catch (error, stackTrace) {
      _updateLoaded(
        generation,
        emit,
        (latest) =>
            latest.copyWith(pendingBatchState: PendingBatchFailure(error)),
      );
      addError(error, stackTrace);
      return;
    }

    _updateLoaded(generation, emit, (latest) {
      final pendingQuestions = practiceQuestionPolicy.selectEligible(
        questions: batch.questions,
        mode: PracticeMode.pending,
        progressSnapshot: latest.progressSnapshot,
        excludedQuestionCodes: {
          for (final question in latest.questions) question.code,
        },
      );
      if (pendingQuestions.isEmpty && batch.hasMore) {
        return latest.copyWith(
          pendingBatchState: PendingBatchFailure(
            StateError(
              'The pending question source reported more results but '
              'returned no new questions.',
            ),
          ),
        );
      }
      return latest.copyWith(
        practiceSession: latest.practiceSession.appendQuestions(
          SessionQuestions(
            questions: pendingQuestions,
            presentationsByQuestionCode: _answerPresentationsFor(
              pendingQuestions,
            ),
          ),
        ),
        pendingBatchState: batch.hasMore
            ? const PendingBatchReady()
            : const PendingBatchExhausted(),
      );
    });
  }

  void _onNextQuestionPressed(
    NextQuestionPressed event,
    Emitter<PracticeState> emit,
  ) {
    final currentState = _navigableState;
    if (currentState == null ||
        !currentState.isPrimaryActionEnabled ||
        currentState.primaryAction == PracticePrimaryAction.finish) {
      return;
    }

    if (currentState.isFilteredPracticeMode) {
      final nextSession = currentState.practiceSession.moveToNextEligible(
        configuration: currentState.configuration,
        progressSnapshot: currentState.progressSnapshot,
      );
      if (nextSession != null) {
        emit(currentState.copyWith(practiceSession: nextSession));
      }
      return;
    }

    if (currentState.primaryAction == PracticePrimaryAction.restart) {
      emit(currentState.restart());
      return;
    }

    emit(
      currentState.copyWith(
        practiceSession: currentState.practiceSession.moveToNext(),
      ),
    );
  }

  void _onPreviousQuestionPressed(
    PreviousQuestionPressed event,
    Emitter<PracticeState> emit,
  ) {
    final currentState = _navigableState;
    if (currentState == null || currentState.currentIndex == 0) {
      return;
    }

    emit(
      currentState.copyWith(
        practiceSession: currentState.practiceSession.moveToPrevious(),
      ),
    );
  }

  void _onQuestionNavigationPressed(
    QuestionNavigationPressed event,
    Emitter<PracticeState> emit,
  ) {
    final currentState = _navigableState;
    if (currentState == null ||
        event.index < 0 ||
        event.index >= currentState.questions.length) {
      return;
    }

    emit(
      currentState.copyWith(
        practiceSession: currentState.practiceSession.moveTo(event.index),
      ),
    );
  }

  Future<void> _onFinishRequested(
    PracticeFinishRequested event,
    Emitter<PracticeState> emit,
  ) async {
    final currentState = state;
    // A second finish request, or one before the session can finish, is
    // ignored on purpose: the summary is frozen once.
    if (currentState is! PracticeLoaded ||
        currentState.summary != null ||
        currentState.configuration.completionDestination !=
            PracticeCompletionDestination.summary ||
        currentState.primaryAction != PracticePrimaryAction.finish ||
        !currentState.isPrimaryActionEnabled) {
      return;
    }

    final summary = PracticeSummary.fromSession(
      session: currentState.practiceSession,
      elapsedTime: sessionClock.elapsed,
      scoring: configuration.scoring,
    );
    var examResultSaveFailed = false;
    final exam = configuration.exam;
    final examSessionId = this.examSessionId;
    if (exam != null && examSessionId != null) {
      // A failed save still shows the result: the person earned it.
      try {
        await questionProgressStore.recordExamResult(
          summary.toExamResultRecord(
            examSessionId: examSessionId,
            examId: exam.id,
            settings: (configuration.origin ?? const ExamOrigin.officialExam())
                .settingsFor(exam),
            startedAt: _startedAt,
            finishedAt: _now(),
          ),
          questions: summary.toExamResultQuestionRecords(),
        );
      } catch (error, stackTrace) {
        examResultSaveFailed = true;
        addError(error, stackTrace);
      }
    }

    if (state case final PracticeLoaded latest) {
      emit(
        latest.copyWith(
          summary: summary,
          examResultSaveFailed: examResultSaveFailed,
        ),
      );
    }
  }

  /// Saves the simulacro in progress as it is now, to continue it later: when
  /// the user pauses it or the app goes to the background (ADR 0009).
  ///
  /// Does nothing outside a simulacro, before its first answer, once it
  /// finished or after it was discarded. A failure is reported, not thrown:
  /// the attempt saved with the last answer remains.
  Future<void> saveExamAttempt() async {
    final currentState = state;
    if (currentState is! PracticeLoaded || currentState.summary != null) {
      return;
    }
    final attempt = _examAttemptOf(currentState);
    if (attempt == null) {
      return;
    }
    try {
      await questionProgressStore.saveExamAttempt(attempt);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  /// Deletes the simulacro in progress, when the user leaves it for good. Its
  /// answers keep counting for progress.
  Future<void> discardExamAttempt() async {
    final id = examSessionId;
    if (id == null) {
      return;
    }
    _examAttemptDiscarded = true;
    try {
      await questionProgressStore.discardExamAttempt(id);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  /// The simulacro of [state] as an attempt to save, or null when there is
  /// nothing to save: outside a simulacro, without answers, or once
  /// discarded.
  ExamAttemptRecord? _examAttemptOf(PracticeLoaded state) {
    final exam = configuration.exam;
    final id = examSessionId;
    if (exam == null ||
        id == null ||
        _examAttemptDiscarded ||
        state.questions.isEmpty ||
        !state.answers.hasSelections) {
      return null;
    }
    final presentations =
        state.practiceSession.questions.presentationsByQuestionCode;
    return ExamAttemptRecord(
      id: id,
      examId: exam.id,
      settings: (configuration.origin ?? const ExamOrigin.officialExam())
          .settingsFor(exam),
      startedAt: _startedAt,
      updatedAt: _now(),
      elapsedTime: sessionClock.elapsed,
      currentPosition: state.currentIndex,
      questions: [
        for (final question in state.questions)
          ExamAttemptQuestionRecord(
            questionCode: question.code,
            section: question.section,
            answerOrder: [
              for (final answer in presentations[question.code]!.answers)
                answer.option,
            ],
            selectedOption: state.answers.selectedOptionFor(question),
          ),
      ],
    );
  }

  /// The session that continues [attempt] with [questions], the ones of the
  /// attempt still in the bank, in its order.
  PracticeSession _resumedSession(
    ExamAttemptRecord attempt,
    List<Question> questions,
  ) {
    final savedByCode = {
      for (final saved in attempt.questions) saved.questionCode: saved,
    };
    final presentations = _answerPresentationsFor(questions);
    final selections = <String, QuestionOption>{};
    var correctCount = 0;
    for (final question in questions) {
      final saved = savedByCode[question.code]!;
      if (QuestionAnswerPresentation.inSavedOrder(question, saved.answerOrder)
          case final presentation?) {
        presentations[question.code] = presentation;
      }
      if (saved.selectedOption case final option?) {
        selections[question.code] = option;
        if (question.isCorrect(option)) {
          correctCount += 1;
        }
      }
    }
    // The question shown when it was saved, or the next one still in the
    // bank.
    final savedCodes = [
      for (final saved in attempt.questions) saved.questionCode,
    ];
    final remainingCodes = {for (final question in questions) question.code};
    final currentCode = savedCodes
        .skip(attempt.currentPosition)
        .followedBy(savedCodes.take(attempt.currentPosition).toList().reversed)
        .firstWhere(remainingCodes.contains);
    return PracticeSession.fromQuestions(
      questions: questions,
      presentationsByQuestionCode: presentations,
      answers: SessionAnswers(
        selectedOptionsByQuestionCode: selections,
        correctAttemptCount: correctCount,
        incorrectAttemptCount: selections.length - correctCount,
      ),
      currentIndex: questions.indexWhere(
        (question) => question.code == currentCode,
      ),
    );
  }

  Future<void> _load(
    Emitter<PracticeState> emit,
    String? selectedSection,
    int generation,
  ) async {
    emit(
      PracticeLoading(
        selectedSection: selectedSection,
        configuration: configuration,
      ),
    );

    try {
      final sourceProgressSnapshot = await questionProgressStore.loadSnapshot();
      if (!_isCurrentSession(generation, emit)) {
        return;
      }
      final pendingOptions = configuration.pendingOptions;
      final batch = await questionSource.load(
        SessionQuestionRequest(
          section: selectedSection,
          excludedQuestionCodes: const {},
          progressSnapshot: sourceProgressSnapshot,
          requestedSize: pendingOptions?.batchSize,
        ),
      );
      if (!_isCurrentSession(generation, emit)) {
        return;
      }
      // The source may complete after progress changes. Re-read and validate
      // its candidates before committing them to the active session.
      final progressSnapshot = await questionProgressStore.loadSnapshot();
      if (!_isCurrentSession(generation, emit)) {
        return;
      }
      final loadedQuestions = practiceQuestionPolicy.selectEligible(
        questions: batch.questions,
        mode: configuration.mode,
        progressSnapshot: progressSnapshot,
      );
      final resumedAttempt = launch.resumedAttempt;
      final loadedState = PracticeLoaded(
        selectedSection: selectedSection,
        practiceSession: resumedAttempt != null && loadedQuestions.isNotEmpty
            ? _resumedSession(resumedAttempt, loadedQuestions)
            : PracticeSession.fromQuestions(
                questions: loadedQuestions,
                presentationsByQuestionCode: _answerPresentationsFor(
                  loadedQuestions,
                ),
              ),
        progressSnapshot: progressSnapshot,
        pendingBatchState: pendingOptions != null && batch.hasMore
            ? const PendingBatchReady()
            : const PendingBatchExhausted(),
        configuration: configuration,
      );
      emit(loadedState);
      if (pendingOptions != null &&
          loadedState.pendingBatchState is PendingBatchReady &&
          loadedState.remainingFilteredQuestions.length <=
              pendingOptions.loadThreshold) {
        add(_PendingRefillRequested(generation));
      }
    } catch (error) {
      if (!_isCurrentSession(generation, emit)) {
        return;
      }
      emit(
        PracticeLoadFailure(
          selectedSection: selectedSection,
          configuration: configuration,
          error: error,
        ),
      );
    }
  }

  bool _isCurrentSession(int generation, Emitter<PracticeState> emit) {
    // Awaited work from an older load is intentionally discarded. Cancellation
    // cannot undo I/O that already started, so generation is the commit guard.
    return _sessions.isCurrent(generation) && !emit.isDone && !isClosed;
  }

  /// Emits [update] of the loaded state, when [generation] is still the
  /// current session and the state is still loaded. Returns whether it did:
  /// the result of older work is dropped on purpose.
  bool _updateLoaded(
    int generation,
    Emitter<PracticeState> emit,
    PracticeLoaded Function(PracticeLoaded latest) update,
  ) {
    if (!_isCurrentSession(generation, emit)) {
      return false;
    }
    final latest = state;
    if (latest is! PracticeLoaded) {
      return false;
    }
    emit(update(latest));
    return true;
  }

  /// The loaded state while the user may move between questions. Moving
  /// while an answer is being recorded is ignored on purpose.
  PracticeLoaded? get _navigableState => switch (state) {
    final PracticeLoaded loaded when !loaded.isRecordingAnswer => loaded,
    _ => null,
  };

  Map<String, QuestionAnswerPresentation> _answerPresentationsFor(
    Iterable<Question> questions,
  ) {
    return {
      for (final question in questions)
        question.code: QuestionAnswerPresentation.forSession(
          question,
          shuffleAnswers: configuration.shuffleAnswers,
          random: _answerShuffleRandom,
        ),
    };
  }

  @override
  Future<void> close() {
    _sessions.invalidate();
    return super.close();
  }
}
