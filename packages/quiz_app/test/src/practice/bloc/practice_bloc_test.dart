import 'dart:async';
import 'dart:math';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/practice/bloc/practice_bloc.dart';
import 'package:quiz_app/src/practice/launch/practice_launch.dart';
import 'package:quiz_app/src/practice/session/practice_session.dart';
import 'package:quiz_app/src/practice/session/practice_session_clock.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_app/src/practice/session/session_question_source.dart';
import 'package:quiz_app/src/practice/launch/exam_origin.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  group('PracticeBloc', () {
    late FakeExamRepository noOpProgressStore;
    late FakeStudyProgressRepository noOpProgressStoreProgress;

    test('loads questions and records an answer', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;

      expect(loaded.questions, hasLength(2));
      expect(loaded.currentQuestion.prompt, 'Primera pregunta');
      expect(loaded.correctAttemptCount, 0);
      expect(loaded.incorrectAttemptCount, 0);

      final answeredFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.answered &&
            state.progressSnapshot.answeredQuestionCount == 1,
      );
      bloc.add(const AnswerPressed(QuestionOption.b));
      final answered = await answeredFuture as PracticeLoaded;

      expect(answered.selectedOption, QuestionOption.b);
      expect(answered.correctAttemptCount, 1);
      expect(answered.incorrectAttemptCount, 0);
      expect(progressStoreProgress.recordedAnswers, hasLength(1));
      expect(
        progressStoreProgress.recordedAnswers.single.questionCode,
        '1A01001',
      );
    });

    test('shuffles answer presentation for loaded questions', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final question = QuizAppFixtures.questions().first;
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => [question],
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        answerShuffleRandom: Random(1),
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;
      final loadedQuestion = loaded.currentQuestion;
      final answerPresentation = loaded.currentAnswerPresentation;

      expect(identical(loadedQuestion, question), isTrue);
      expect(loadedQuestion.correctOption, QuestionOption.b);
      expect(
        loadedQuestion.answers.map((answer) => answer.option),
        QuestionOption.values,
      );
      expect(
        answerPresentation.answers.map((answer) => answer.option),
        isNot([
          QuestionOption.a,
          QuestionOption.b,
          QuestionOption.c,
          QuestionOption.d,
        ]),
      );
      expect(
        answerPresentation.answers.indexWhere(
          (answer) => answer.option == QuestionOption.b,
        ),
        isNot(1),
      );
    });

    test('keeps original answer order when shuffling is disabled', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => [QuizAppFixtures.questions().first],
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        answerShuffleRandom: Random(1),
        configuration: const PracticeSessionConfiguration.standard(
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;

      expect(
        loaded.currentAnswerPresentation.answers.map((answer) => answer.option),
        QuestionOption.values,
      );
    });

    test(
      'keeps original answer order for a non-shuffleable question',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        final nonShuffleableQuestion = Question(
          code: '1A01003',
          section: '1A',
          prompt: 'Tercera pregunta',
          answers: const [
            QuestionAnswer(option: QuestionOption.a, text: 'Respuesta A'),
            QuestionAnswer(option: QuestionOption.b, text: 'Respuesta B'),
            QuestionAnswer(option: QuestionOption.c, text: 'Respuesta C'),
            QuestionAnswer(
              option: QuestionOption.d,
              text: 'Las respuestas A y B son correctas',
            ),
          ],
          correctOption: QuestionOption.d,
          reference: 'Norma tercera',
          shuffleable: false,
        );
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => [nonShuffleableQuestion],
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          answerShuffleRandom: Random(1),
        );
        addTearDown(bloc.close);

        final loadedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded,
        );
        bloc.add(const PracticeStarted());
        final loaded = await loadedFuture as PracticeLoaded;

        expect(
          loaded.currentAnswerPresentation.answers.map(
            (answer) => answer.option,
          ),
          QuestionOption.values,
        );
      },
    );

    test('advances after answering', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      await loadedFuture;

      final answeredFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.answered &&
            state.progressSnapshot.answeredQuestionCount == 1,
      );
      bloc.add(const AnswerPressed(QuestionOption.b));
      await answeredFuture;

      final advancedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.currentIndex == 1 &&
            !state.answered,
      );
      bloc.add(const NextQuestionPressed());
      final advanced = await advancedFuture as PracticeLoaded;

      expect(advanced.currentQuestion.prompt, 'Segunda pregunta');
      expect(advanced.correctAttemptCount, 1);
      expect(advanced.incorrectAttemptCount, 0);
    });

    test('does not advance while an answer is being recorded', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress = _SlowStudyProgressRepository();
      addTearDown(progressStoreProgress.close);
      addTearDown(progressStore.close);
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      await loadedFuture;

      final recordingFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded && state.isRecordingAnswer,
      );
      bloc.add(const AnswerPressed(QuestionOption.b));
      final recording = await recordingFuture as PracticeLoaded;

      expect(recording.answered, isTrue);
      expect(recording.currentIndex, 0);

      bloc.add(const NextQuestionPressed());
      await Future<void>.delayed(Duration.zero);

      expect((bloc.state as PracticeLoaded).currentIndex, 0);

      progressStoreProgress.completePendingRecords();

      final recordedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.answered &&
            !state.isRecordingAnswer,
      );
      await recordedFuture;

      final advancedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded && state.currentIndex == 1,
      );
      bloc.add(const NextQuestionPressed());
      final advanced = await advancedFuture as PracticeLoaded;

      expect(advanced.currentQuestion.prompt, 'Segunda pregunta');
    });

    test('does not go back while an answer is being recorded', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress = _SlowStudyProgressRepository();
      addTearDown(progressStoreProgress.close);
      addTearDown(progressStore.close);
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      await loadedFuture;

      final secondQuestionFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded && state.currentIndex == 1,
      );
      bloc.add(const NextQuestionPressed());
      await secondQuestionFuture;

      final recordingFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded && state.isRecordingAnswer,
      );
      bloc.add(const AnswerPressed(QuestionOption.b));
      await recordingFuture;

      bloc.add(const PreviousQuestionPressed());
      await Future<void>.delayed(Duration.zero);

      expect((bloc.state as PracticeLoaded).currentIndex, 1);
      progressStoreProgress.completePendingRecords();
    });

    test('skips ahead without answering', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      await loadedFuture;

      final skippedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.currentIndex == 1 &&
            !state.answered,
      );
      bloc.add(const NextQuestionPressed());
      final skipped = await skippedFuture as PracticeLoaded;

      expect(skipped.currentQuestion.prompt, 'Segunda pregunta');
      expect(skipped.correctAttemptCount, 0);
      expect(skipped.incorrectAttemptCount, 0);
      expect(progressStoreProgress.recordedAnswers, isEmpty);
    });

    test('goes back to a skipped question and can still answer it', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      await loadedFuture;

      final skippedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded && state.currentIndex == 1,
      );
      bloc.add(const NextQuestionPressed());
      await skippedFuture;

      final backFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.currentIndex == 0 &&
            !state.answered,
      );
      bloc.add(const PreviousQuestionPressed());
      await backFuture;

      final answeredFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.answered &&
            !state.isRecordingAnswer,
      );
      bloc.add(const AnswerPressed(QuestionOption.b));
      final answered = await answeredFuture as PracticeLoaded;

      expect(answered.currentQuestion.prompt, 'Primera pregunta');
      expect(answered.selectedOption, QuestionOption.b);
    });

    test(
      'remembers each question\'s own answer when navigating back',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => QuizAppFixtures.questions(),
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
        );
        addTearDown(bloc.close);

        final loadedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded,
        );
        bloc.add(const PracticeStarted());
        await loadedFuture;

        final firstAnsweredFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer,
        );
        bloc.add(const AnswerPressed(QuestionOption.b));
        await firstAnsweredFuture;

        final advancedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded && state.currentIndex == 1,
        );
        bloc.add(const NextQuestionPressed());
        await advancedFuture;

        expect((bloc.state as PracticeLoaded).answered, isFalse);

        final backFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.currentIndex == 0 &&
              state.answered,
        );
        bloc.add(const PreviousQuestionPressed());
        final back = await backFuture as PracticeLoaded;

        expect(back.selectedOption, QuestionOption.b);
      },
    );

    test(
      'mistake review brings a wrong answer back until it is right',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => [QuizAppFixtures.questions().first],
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          configuration: const PracticeSessionConfiguration.mistakeReview(),
        );
        addTearDown(bloc.close);
        Future<PracticeLoaded> next(bool Function(PracticeLoaded) test) async {
          return await bloc.stream.firstWhere(
            (state) => state is PracticeLoaded && test(state),
          ) as PracticeLoaded;
        }

        final loaded = next((state) => true);
        bloc.add(const PracticeStarted());
        await loaded;

        final wrong = next(
          (state) => state.answered && !state.isRecordingAnswer,
        );
        bloc.add(const AnswerPressed(QuestionOption.a));
        expect((await wrong).primaryAction, PracticePrimaryAction.next);

        final reopened = next((state) => !state.answered);
        bloc.add(const NextQuestionPressed());
        expect((await reopened).currentQuestion.code, '1A01001');

        final right = next(
          (state) => state.answered && !state.isRecordingAnswer,
        );
        bloc.add(const AnswerPressed(QuestionOption.b));
        final finished = await right;

        expect(finished.primaryAction, PracticePrimaryAction.finish);
        expect(finished.incorrectAttemptCount, 1);
        expect(finished.correctAttemptCount, 1);
        expect(progressStoreProgress.recordedAnswers, hasLength(2));
      },
    );

    group('finishing a session', () {
      late _FakePracticeSessionClock sessionClock;

      setUp(() {
        noOpProgressStore = FakeExamRepository();
        noOpProgressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        sessionClock = _FakePracticeSessionClock(
          const Duration(minutes: 1, seconds: 1),
        );
      });

      tearDown(() => noOpProgressStore.close());

      PracticeBloc build({
        PracticeSessionConfiguration configuration = _simulacro,
        FakeExamRepository? store,
      }) {
        return _buildPracticeBloc(
          loadQuestions: (_) async => QuizAppFixtures.questions(),
          examRepository: store ?? noOpProgressStore,
          studyProgressRepository: noOpProgressStoreProgress,
          configuration: configuration,
          sessionClock: sessionClock,
          now: () => _simulacroStartedAt,
        );
      }

      blocTest<PracticeBloc, PracticeState>(
        'saves a copy of the settings of a preset drawn from a search',
        build: () => build(
          configuration: const PracticeSessionConfiguration.exam(
            exam: ExamSpecification(
              id: 'quick',
              questionCount: 10,
              feedback: ImmediateExamFeedback(),
              termDefinitions: AvailableExamTermDefinitions(),
            ),
            origin: ExamOrigin(
              presetName: 'Repaso rápido',
              searchText: 'frenos',
            ),
          ),
        ),
        seed: _answeredLastQuestionState,
        act: (bloc) => bloc.add(const PracticeFinishRequested()),
        verify: (bloc) {
          final (result, _) = noOpProgressStore.recordedExamResults.single;
          expect(result.examId, 'quick');
          expect(
            result.settings,
            const ExamResultSettings(
              presetName: 'Repaso rápido',
              questionCount: 10,
              feedback: ImmediateExamFeedback(),
              searchText: 'frenos',
              termDefinitions: AvailableExamTermDefinitions(),
            ),
          );
          expect(result.settings.isOfficialExam, isFalse);
        },
      );

      blocTest<PracticeBloc, PracticeState>(
        'saves a finished simulacro with its questions',
        build: build,
        seed: _answeredLastQuestionState,
        act: (bloc) => bloc.add(const PracticeFinishRequested()),
        verify: (bloc) {
          final (result, questions) =
              noOpProgressStore.recordedExamResults.single;
          expect(
            result,
            ExamResultRecord(
              id: _simulacroStartedAt.microsecondsSinceEpoch,
              examId: QuizAppFixtures.exam.id,
              settings: ExamResultSettings.officialExam(QuizAppFixtures.exam),
              startedAt: _simulacroStartedAt,
              finishedAt: _simulacroStartedAt,
              elapsedTime: const Duration(minutes: 1, seconds: 1),
              correctCount: 1,
              incorrectCount: 0,
              unansweredCount: 1,
              scoreRatio: 0.5,
            ),
          );
          final [first, second] = QuizAppFixtures.questions();
          expect(questions, [
            ExamResultQuestionRecord(
              questionCode: first.code,
              section: first.section,
              selectedOption: null,
              correctOption: first.correctOption,
            ),
            ExamResultQuestionRecord(
              questionCode: second.code,
              section: second.section,
              selectedOption: QuestionOption.a,
              correctOption: second.correctOption,
            ),
          ]);
          expect(bloc.state, isA<PracticeLoaded>());
          expect((bloc.state as PracticeLoaded).examResultSaveFailed, isFalse);
          expect((bloc.state as PracticeLoaded).examResult, result);
        },
      );

      blocTest<PracticeBloc, PracticeState>(
        'scores and saves a simulacro with the rules of its preset',
        build: () => build(
          configuration: const PracticeSessionConfiguration.exam(
            exam: ExamSpecification(
              id: 'penalty',
              questionCount: 2,
              scoring: PointsExamScoring(unansweredPoints: -0.5),
              draw: MistakesFirstExamDraw(),
            ),
            origin: ExamOrigin(presetName: 'Con penalización'),
          ),
        ),
        seed: _answeredLastQuestionState,
        act: (bloc) => bloc.add(const PracticeFinishRequested()),
        verify: (bloc) {
          final (result, _) = noOpProgressStore.recordedExamResults.single;
          expect(
            result.settings.scoring,
            const PointsExamScoring(unansweredPoints: -0.5),
          );
          expect(result.settings.draw, const MistakesFirstExamDraw());
          // One correct and one unanswered: 1 − 0.5 of 2 points.
          expect(result.scoreRatio, 0.25);
          final summary = (bloc.state as PracticeLoaded).summary!;
          expect(summary.points, 0.5);
          expect(summary.scoresInPoints, isTrue);
        },
      );

      test('still shows the summary when saving it fails', () async {
        final store = _FailingExamResultStore();
        addTearDown(store.close);
        final bloc = build(store: store);
        addTearDown(bloc.close);
        bloc
          ..emit(_answeredLastQuestionState())
          ..add(const PracticeFinishRequested());
        final finished = await bloc.stream.firstWhere(
          (state) => state is PracticeLoaded && state.summary != null,
        );

        expect((finished as PracticeLoaded).examResultSaveFailed, isTrue);
      });

      test('tags simulacro answers with the session id, only there', () async {
        final simulacro = build();
        final practice = build(
          configuration: const PracticeSessionConfiguration.standard(),
        );
        addTearDown(simulacro.close);
        addTearDown(practice.close);

        for (final bloc in [simulacro, practice]) {
          bloc
            ..emit(_unansweredPracticeState(configuration: bloc.configuration))
            ..add(const AnswerPressed(QuestionOption.b));
          await bloc.stream.firstWhere(
            (state) => state is PracticeLoaded && !state.isRecordingAnswer,
          );
        }

        expect(
          noOpProgressStoreProgress.recordedAnswers.map(
            (answer) => answer.examSessionId,
          ),
          [_simulacroStartedAt.microsecondsSinceEpoch, null],
        );
      });

      blocTest<PracticeBloc, PracticeState>(
        'freezes the summary of a simulacro with the session clock time',
        build: build,
        seed: _answeredLastQuestionState,
        act: (bloc) => bloc.add(const PracticeFinishRequested()),
        expect: () => [
          isA<PracticeLoaded>().having(
            (state) => state.summary,
            'summary',
            isA<PracticeSummary>()
                .having(
                  (summary) => summary.elapsedTime,
                  'elapsedTime',
                  const Duration(minutes: 1, seconds: 1),
                )
                .having(
                  (summary) => summary.correctQuestionCount,
                  'correctQuestionCount',
                  1,
                )
                .having(
                  (summary) => summary.unansweredQuestionCount,
                  'unansweredQuestionCount',
                  1,
                ),
          ),
        ],
      );

      blocTest<PracticeBloc, PracticeState>(
        'freezes the summary only once',
        build: build,
        seed: _answeredLastQuestionState,
        act: (bloc) async {
          bloc.add(const PracticeFinishRequested());
          await Future<void>.delayed(Duration.zero);
          sessionClock.elapsed = const Duration(minutes: 5);
          bloc.add(const PracticeFinishRequested());
        },
        expect: () => [
          isA<PracticeLoaded>().having(
            (state) => state.summary?.elapsedTime,
            'summary.elapsedTime',
            const Duration(minutes: 1, seconds: 1),
          ),
        ],
      );

      blocTest<PracticeBloc, PracticeState>(
        'ignores a finish request before the last question is answered',
        build: build,
        seed: () => _unansweredPracticeState(
          currentIndex: 1,
          configuration: _simulacro,
        ),
        act: (bloc) => bloc.add(const PracticeFinishRequested()),
        expect: () => <PracticeState>[],
      );

      blocTest<PracticeBloc, PracticeState>(
        'ignores a finish request from a session without a summary',
        build: () => build(
          configuration: const PracticeSessionConfiguration.singleQuestion(),
        ),
        seed: () => _answeredLastQuestionState(
          configuration: const PracticeSessionConfiguration.singleQuestion(),
        ),
        act: (bloc) => bloc.add(const PracticeFinishRequested()),
        expect: () => <PracticeState>[],
      );
    });

    blocTest<PracticeBloc, PracticeState>(
      'does not go back past the first question',
      setUp: () {
        noOpProgressStore = FakeExamRepository();
        noOpProgressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
      },
      build: () => _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: noOpProgressStore,
        studyProgressRepository: noOpProgressStoreProgress,
      ),
      seed: _unansweredPracticeState,
      act: (bloc) => bloc.add(const PreviousQuestionPressed()),
      expect: () => <PracticeState>[],
      tearDown: () => noOpProgressStore.close(),
    );

    test('jumps directly to a selected question', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;

      expect(loaded.isQuestionDrawerNavigationEnabled, isTrue);

      final jumpedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded && state.currentIndex == 1,
      );
      bloc.add(const QuestionNavigationPressed(1));
      final jumped = await jumpedFuture as PracticeLoaded;

      expect(jumped.currentQuestion.prompt, 'Segunda pregunta');
    });

    blocTest<PracticeBloc, PracticeState>(
      'ignores question navigation with an invalid index',
      setUp: () {
        noOpProgressStore = FakeExamRepository();
        noOpProgressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
      },
      build: () => _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: noOpProgressStore,
        studyProgressRepository: noOpProgressStoreProgress,
      ),
      seed: _unansweredPracticeState,
      act: (bloc) => bloc.add(const QuestionNavigationPressed(12)),
      expect: () => <PracticeState>[],
      tearDown: () => noOpProgressStore.close(),
    );

    test(
      'ignores question navigation while an answer is being recorded',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress = _SlowStudyProgressRepository();
        addTearDown(progressStoreProgress.close);
        addTearDown(progressStore.close);
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => QuizAppFixtures.questions(),
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
        );
        addTearDown(bloc.close);

        final loadedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded,
        );
        bloc.add(const PracticeStarted());
        await loadedFuture;

        final recordingFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded && state.isRecordingAnswer,
        );
        bloc.add(const AnswerPressed(QuestionOption.b));
        await recordingFuture;

        bloc.add(const QuestionNavigationPressed(1));
        await Future<void>.delayed(Duration.zero);

        expect((bloc.state as PracticeLoaded).currentIndex, 0);

        final recordedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer,
        );
        progressStoreProgress.completePendingRecords();
        await recordedFuture;
      },
    );

    blocTest<PracticeBloc, PracticeState>(
      'requires the last question to be answered before advancing further',
      setUp: () {
        noOpProgressStore = FakeExamRepository();
        noOpProgressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
      },
      build: () => _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: noOpProgressStore,
        studyProgressRepository: noOpProgressStoreProgress,
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
      ),
      seed: () => _unansweredPracticeState(
        currentIndex: 1,
        configuration: const PracticeSessionConfiguration.exam(
          exam: QuizAppFixtures.exam,
        ),
      ),
      act: (bloc) => bloc.add(const NextQuestionPressed()),
      expect: () => <PracticeState>[],
      tearDown: () => noOpProgressStore.close(),
    );

    test(
      'review mode loops remaining questions until all are correct',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        for (final question in QuizAppFixtures.questions()) {
          await progressStoreProgress.recordAnswer(
            QuizAppFixtures.answerRecord(question, correct: false),
          );
        }
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => QuizAppFixtures.questions(),
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          configuration: const PracticeSessionConfiguration.review(),
        );
        addTearDown(bloc.close);

        final loadedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded,
        );
        bloc.add(const PracticeStarted());
        final loaded = await loadedFuture as PracticeLoaded;

        expect(loaded.questions, hasLength(2));
        expect(loaded.mode, PracticeMode.review);

        final firstAnsweredFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer &&
              state.incorrectAttemptCount == 1,
        );
        bloc.add(const AnswerPressed(QuestionOption.a));
        await firstAnsweredFuture;

        final advancedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.currentQuestion.prompt == 'Segunda pregunta' &&
              !state.answered,
        );
        bloc.add(const NextQuestionPressed());
        await advancedFuture;

        final secondAnsweredFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer &&
              state.correctAttemptCount == 1,
        );
        bloc.add(const AnswerPressed(QuestionOption.a));
        await secondAnsweredFuture;

        final loopedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.remainingFilteredQuestions.length == 1 &&
              state.currentQuestion.prompt == 'Primera pregunta' &&
              !state.answered,
        );
        bloc.add(const NextQuestionPressed());
        final looped = await loopedFuture as PracticeLoaded;

        expect(looped.questions, hasLength(2));

        final completedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer &&
              state.isFilteredPracticeComplete,
        );
        bloc.add(const AnswerPressed(QuestionOption.b));
        final completed = await completedFuture as PracticeLoaded;

        expect(completed.correctAttemptCount, 2);
        expect(completed.incorrectAttemptCount, 1);
      },
    );

    test(
      'review mode allows repeated attempts at one incorrect question',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        await progressStoreProgress.recordAnswer(
          QuizAppFixtures.answerRecord(
            QuizAppFixtures.questions().first,
            correct: false,
          ),
        );
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => [QuizAppFixtures.questions().first],
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          configuration: const PracticeSessionConfiguration.review(),
        );
        addTearDown(bloc.close);

        final loadedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded,
        );
        bloc.add(const PracticeStarted());
        await loadedFuture;

        for (var attempt = 1; attempt <= 2; attempt += 1) {
          final answeredFuture = _waitForPracticeState(
            bloc,
            (state) =>
                state is PracticeLoaded &&
                state.incorrectAttemptCount == attempt &&
                state.answered &&
                !state.isRecordingAnswer,
          );
          bloc.add(const AnswerPressed(QuestionOption.a));
          await answeredFuture;

          final reopenedFuture = _waitForPracticeState(
            bloc,
            (state) =>
                state is PracticeLoaded &&
                state.incorrectAttemptCount == attempt &&
                !state.answered,
          );
          bloc.add(const NextQuestionPressed());
          await reopenedFuture;
        }

        final completedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.correctAttemptCount == 1 &&
              state.incorrectAttemptCount == 2 &&
              state.answered &&
              !state.isRecordingAnswer &&
              state.isFilteredPracticeComplete,
        );
        bloc.add(const AnswerPressed(QuestionOption.b));
        await completedFuture;

        expect(progressStoreProgress.recordedAnswers, hasLength(4));
        expect(
          progressStoreProgress.recordedAnswers.map(
            (answer) => answer.selectedOption,
          ),
          [
            QuestionOption.a,
            QuestionOption.a,
            QuestionOption.a,
            QuestionOption.b,
          ],
        );
      },
    );

    test('pending mode loops remaining unanswered questions until all are answered', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => QuizAppFixtures.questions(),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(),
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;

      expect(loaded.questions, hasLength(2));
      expect(loaded.mode, PracticeMode.pending);

      final firstAnsweredFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.answered &&
            !state.isRecordingAnswer &&
            state.incorrectAttemptCount == 1,
      );
      bloc.add(const AnswerPressed(QuestionOption.a));
      await firstAnsweredFuture;

      final advancedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.remainingFilteredQuestions.length == 1 &&
            state.currentQuestion.prompt == 'Segunda pregunta' &&
            !state.answered,
      );
      bloc.add(const NextQuestionPressed());
      await advancedFuture;

      final completedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.answered &&
            !state.isRecordingAnswer &&
            state.isFilteredPracticeComplete,
      );
      bloc.add(const AnswerPressed(QuestionOption.a));
      final completed = await completedFuture as PracticeLoaded;

      expect(completed.correctAttemptCount, 1);
      expect(completed.incorrectAttemptCount, 1);
    });

    test('pending mode loads more questions when five remain', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.manyQuestions(15);
      final loadMoreCalls = <Set<String>>[];
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => questions.take(10).toList(growable: false),
        loadMoreQuestions: (_, loadedQuestionCodes, progressSnapshot) async {
          loadMoreCalls.add({...loadedQuestionCodes});
          final batch = questions
              .where(
                (question) =>
                    !loadedQuestionCodes.contains(question.code) &&
                    progressSnapshot.progressFor(question.code) == null,
              )
              .take(10)
              .toList(growable: false);
          return PendingQuestionBatch(questions: batch, hasMore: false);
        },
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(),
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;

      expect(loaded.questions, hasLength(10));

      for (var answeredCount = 1; answeredCount < 5; answeredCount += 1) {
        final answeredFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer &&
              state.progressSnapshot.answeredQuestionCount == answeredCount,
        );
        bloc.add(const AnswerPressed(QuestionOption.a));
        await answeredFuture;

        final advancedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              !state.answered &&
              state.currentQuestion.prompt == 'Pregunta ${answeredCount + 1}',
        );
        bloc.add(const NextQuestionPressed());
        await advancedFuture;
      }

      expect(loadMoreCalls, isEmpty);

      final refilledFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.questions.length == 15 &&
            state.progressSnapshot.answeredQuestionCount == 5,
      );
      bloc.add(const AnswerPressed(QuestionOption.a));
      final refilled = await refilledFuture as PracticeLoaded;

      expect(loadMoreCalls, hasLength(1));
      expect(loadMoreCalls.single, contains('1A00010'));
      // The full, stable set of already-loaded codes is passed (including
      // answered ones) so the caller never re-fetches a duplicate.
      expect(loadMoreCalls.single, contains('1A00001'));
      expect(refilled.remainingFilteredQuestions, hasLength(10));
      expect(
        refilled.remainingFilteredQuestions.map((question) => question.prompt),
        contains('Pregunta 15'),
      );
      expect(refilled.pendingBatchState, isA<PendingBatchExhausted>());
    });

    test('uses hasMore for an exact-size final pending batch', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.manyQuestions(11);
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => [questions.first],
        loadMoreQuestions: (_, _, _) async =>
            PendingQuestionBatch(questions: questions.skip(1), hasMore: false),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(
          options: PendingPracticeOptions(batchSize: 10),
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      final exhaustedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.questions.length == 11 &&
            state.pendingBatchState is PendingBatchExhausted,
      );
      bloc.add(const PracticeStarted());
      final exhausted = await exhaustedFuture as PracticeLoaded;

      expect(exhausted.questions, hasLength(11));
      expect(exhausted.pendingBatchState, isA<PendingBatchExhausted>());
    });

    test('confirms exhaustion from an empty pending batch', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => [],
        loadMoreQuestions: (_, _, _) async =>
            PendingQuestionBatch(questions: const [], hasMore: false),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      final exhaustedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.questions.isEmpty &&
            state.pendingBatchState is PendingBatchExhausted,
      );
      bloc.add(const PracticeStarted());
      final exhausted = await exhaustedFuture as PracticeLoaded;

      expect(exhausted.isFilteredPracticeComplete, isTrue);
    });

    test('reports exhaustion from the initial pending batch', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final bloc = PracticeBloc(
        launch: practiceLaunchFactory.pending(
          catalog: QuestionCatalog(QuizAppFixtures.manyQuestions(2)),
          shuffleAnswers: false,
          options: PendingPracticeOptions(
            initialQuestionCount: 2,
            initialQuestionCountsBySection: const {'1A': 2},
          ),
        ),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      bloc.add(const PracticeStarted());
      final loaded = await loadedFuture as PracticeLoaded;

      expect(loaded.questions, hasLength(2));
      expect(loaded.pendingBatchState, isA<PendingBatchExhausted>());
    });

    test('revalidates an initial batch against newer progress', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.manyQuestions(2);
      final initialBatch = Completer<List<Question>>();
      var loadStarted = false;
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) {
          loadStarted = true;
          return initialBatch.future;
        },
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      bloc.add(const PracticeStarted());
      await waitUntil(() => loadStarted);
      await progressStoreProgress.recordAnswer(
        QuizAppFixtures.answerRecord(questions.first),
      );
      final loadedFuture = _waitForPracticeState(
        bloc,
        (state) => state is PracticeLoaded,
      );
      initialBatch.complete(questions);
      final loaded = await loadedFuture as PracticeLoaded;

      expect(loaded.questions.map((question) => question.code), [
        questions.last.code,
      ]);
    });

    test('filters duplicate questions from a pending batch', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final questions = QuizAppFixtures.manyQuestions(2);
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => [questions.first],
        loadMoreQuestions: (_, _, _) async =>
            PendingQuestionBatch(questions: questions, hasMore: false),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      final exhaustedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.questions.length == 2 &&
            state.pendingBatchState is PendingBatchExhausted,
      );
      bloc.add(const PracticeStarted());
      final exhausted = await exhaustedFuture as PracticeLoaded;

      expect(
        exhausted.questions.map((question) => question.code).toSet(),
        hasLength(2),
      );
    });

    test('rejects a non-advancing pending source', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final question = QuizAppFixtures.manyQuestions(1).single;
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) async => [question],
        loadMoreQuestions: (_, _, _) async =>
            SessionQuestionBatch(questions: [question], hasMore: true),
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      final failedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.pendingBatchState is PendingBatchFailure,
      );
      bloc.add(const PracticeStarted());
      final failed = await failedFuture as PracticeLoaded;

      expect(failed.questions, [question]);
      expect(
        (failed.pendingBatchState as PendingBatchFailure).error,
        isA<StateError>(),
      );
    });

    test(
      'retries a failed pending batch without restarting the session',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        var loadMoreCallCount = 0;
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => [],
          loadMoreQuestions: (_, _, _) async {
            loadMoreCallCount += 1;
            if (loadMoreCallCount == 1) {
              throw StateError('Temporary batch failure.');
            }
            return PendingQuestionBatch(
              questions: [QuizAppFixtures.manyQuestions(1).single],
              hasMore: false,
            );
          },
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          configuration: PracticeSessionConfiguration.pending(
            shuffleAnswers: false,
          ),
        );
        addTearDown(bloc.close);

        final failedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.pendingBatchState is PendingBatchFailure,
        );
        bloc.add(const PracticeStarted());
        final failed = await failedFuture as PracticeLoaded;

        expect(failed.questions, isEmpty);
        expect(failed.isFilteredPracticeComplete, isFalse);

        final retriedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.questions.length == 1 &&
              state.pendingBatchState is PendingBatchExhausted,
        );
        bloc.add(const PendingBatchRetried());
        final retried = await retriedFuture as PracticeLoaded;

        expect(loadMoreCallCount, 2);
        expect(retried.questions.single.code, '1A00001');
      },
    );

    test('asks only for the configured section, also when refilling', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final loadedSections = <String?>[];
      final refilledSections = <String?>[];
      final bloc = _buildPracticeBloc(
        loadQuestions: (section) async {
          loadedSections.add(section);
          return [
            QuizAppFixtures.reviewQuestions().firstWhere(
              (question) => question.section == section,
            ),
          ];
        },
        loadMoreQuestions: (section, _, _) async {
          refilledSections.add(section);
          return PendingQuestionBatch(questions: const [], hasMore: false);
        },
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
        configuration: PracticeSessionConfiguration.pending(
          section: '1B',
          shuffleAnswers: false,
        ),
      );
      addTearDown(bloc.close);

      final exhaustedFuture = _waitForPracticeState(
        bloc,
        (state) =>
            state is PracticeLoaded &&
            state.pendingBatchState is PendingBatchExhausted,
      );
      bloc.add(const PracticeStarted());
      final loaded = await exhaustedFuture as PracticeLoaded;

      expect(loaded.section, '1B');
      expect(loaded.questions.single.section, '1B');
      expect(loadedSections, ['1B']);
      expect(refilledSections, ['1B']);
    });

    test(
      'preserves navigation and answers when a pending refill finishes',
      () async {
        final progressStore = FakeExamRepository.closedAfterTest();
        final progressStoreProgress =
            FakeStudyProgressRepository.closedAfterTest();
        final refill = Completer<PendingQuestionBatch>();
        final refillStarted = Completer<void>();
        final bloc = _buildPracticeBloc(
          loadQuestions: (_) async => QuizAppFixtures.manyQuestions(6),
          loadMoreQuestions: (_, _, _) {
            refillStarted.complete();
            return refill.future;
          },
          examRepository: progressStore,
          studyProgressRepository: progressStoreProgress,
          configuration: PracticeSessionConfiguration.pending(
            shuffleAnswers: false,
          ),
        );
        addTearDown(bloc.close);

        final loadedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded,
        );
        bloc.add(const PracticeStarted());
        await loadedFuture;

        final recordedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.answered &&
              !state.isRecordingAnswer,
        );
        bloc.add(const AnswerPressed(QuestionOption.a));
        await recordedFuture;
        await refillStarted.future;

        final navigatedFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded && state.currentIndex == 1,
        );
        bloc.add(const NextQuestionPressed());
        await navigatedFuture;

        final secondRecordedFuture = _waitForPracticeState(
          bloc,
          (state) =>
              state is PracticeLoaded &&
              state.currentIndex == 1 &&
              state.answered &&
              !state.isRecordingAnswer,
        );
        bloc.add(const AnswerPressed(QuestionOption.a));
        await secondRecordedFuture;

        final refilledFuture = _waitForPracticeState(
          bloc,
          (state) => state is PracticeLoaded && state.questions.length == 8,
        );
        refill.complete(
          PendingQuestionBatch(
            questions: QuizAppFixtures.manyQuestions(8).skip(6),
            hasMore: false,
          ),
        );
        final refilled = await refilledFuture as PracticeLoaded;

        expect(refilled.currentIndex, 1);
        expect(refilled.currentQuestion.code, '1A00002');
        expect(refilled.selectedOptionsByQuestionCode, {
          '1A00001': QuestionOption.a,
          '1A00002': QuestionOption.a,
        });
      },
    );

    test('ignores a load result that completes while closing', () async {
      final progressStore = FakeExamRepository.closedAfterTest();
      final progressStoreProgress =
          FakeStudyProgressRepository.closedAfterTest();
      final loadCompleter = Completer<List<Question>>();
      var loadStarted = false;
      final bloc = _buildPracticeBloc(
        loadQuestions: (_) {
          loadStarted = true;
          return loadCompleter.future;
        },
        examRepository: progressStore,
        studyProgressRepository: progressStoreProgress,
      );

      bloc.add(const PracticeStarted());
      await waitUntil(() => loadStarted);

      final closeFuture = bloc.close();
      loadCompleter.complete(QuizAppFixtures.questions());
      await closeFuture;

      expect(bloc.state, isA<PracticeLoading>());
      expect(progressStoreProgress.recordedAnswers, isEmpty);
    });
  });
}

typedef PendingQuestionBatch = SessionQuestionBatch;
typedef _LoadQuestions = Future<List<Question>> Function(String? section);
typedef _LoadMoreQuestions = Future<SessionQuestionBatch> Function(
  String? section,
  Set<String> loadedQuestionCodes,
  QuestionProgressSnapshot progressSnapshot,
);

PracticeBloc _buildPracticeBloc({
  required _LoadQuestions loadQuestions,
  _LoadMoreQuestions? loadMoreQuestions,
  required FakeExamRepository examRepository,
  FakeStudyProgressRepository? studyProgressRepository,
  PracticeSessionConfiguration configuration =
      const PracticeSessionConfiguration.standard(),
  PracticeSessionClock? sessionClock,
  DateTime Function()? now,
  Random? answerShuffleRandom,
}) {
  return PracticeBloc(
    studyProgressRepository:
        studyProgressRepository ??
        FakeStudyProgressRepository.closedAfterTest(),
    launch: PracticeLaunch(
      configuration: configuration,
      source: _CallbackSessionQuestionSource(
        mode: configuration.mode,
        loadQuestions: loadQuestions,
        loadMoreQuestions: loadMoreQuestions,
      ),
    ),
    examRepository: examRepository,
    sessionClock: sessionClock,
    now: now,
    answerShuffleRandom: answerShuffleRandom,
  );
}

final class _CallbackSessionQuestionSource implements SessionQuestionSource {
  _CallbackSessionQuestionSource({
    required this.mode,
    required this.loadQuestions,
    required this.loadMoreQuestions,
  });

  @override
  final PracticeMode mode;
  final _LoadQuestions loadQuestions;
  final _LoadMoreQuestions? loadMoreQuestions;
  final Set<String?> _initiallyLoadedSections = {};

  @override
  Future<SessionQuestionBatch> load(SessionQuestionRequest request) async {
    final loadMore = loadMoreQuestions;
    if (loadMore == null || _initiallyLoadedSections.add(request.section)) {
      return SessionQuestionBatch(
        questions: await loadQuestions(request.section),
        hasMore: loadMore != null,
      );
    }
    return loadMore(
      request.section,
      request.excludedQuestionCodes,
      request.progressSnapshot,
    );
  }
}

Future<PracticeState> _waitForPracticeState(
  PracticeBloc bloc,
  bool Function(PracticeState state) predicate,
) {
  return firstWithin(
    bloc.stream,
    predicate,
    describeCurrent: () => bloc.state.runtimeType,
  );
}

PracticeLoaded _unansweredPracticeState({
  int currentIndex = 0,
  PracticeSessionConfiguration configuration =
      const PracticeSessionConfiguration.standard(),
}) {
  return PracticeLoaded(
    configuration: configuration,
    practiceSession: PracticeSession.fromQuestions(
      questions: QuizAppFixtures.questions(),
      currentIndex: currentIndex,
    ),
  );
}

const _simulacro = PracticeSessionConfiguration.exam(
  exam: QuizAppFixtures.exam,
);

final _simulacroStartedAt = DateTime(2026, 12, 2, 18);

final class _FailingExamResultStore extends FakeExamRepository {
  @override
  Future<void> recordExamResult(
    ExamResultRecord result, {
    required List<ExamResultQuestionRecord> questions,
  }) {
    throw StateError('Disk full.');
  }
}

/// The second and last question answered correctly, the first one skipped.
PracticeLoaded _answeredLastQuestionState({
  PracticeSessionConfiguration configuration = _simulacro,
}) {
  final state = _unansweredPracticeState(
    currentIndex: 1,
    configuration: configuration,
  );
  return state.copyWith(
    practiceSession: state.practiceSession.recordSelection(QuestionOption.a),
  );
}

final class _FakePracticeSessionClock implements PracticeSessionClock {
  _FakePracticeSessionClock(this.elapsed);

  @override
  Duration elapsed;
}

final class _SlowStudyProgressRepository extends FakeStudyProgressRepository {
  final List<Completer<void>> _pendingRecords = [];

  @override
  Future<void> recordAnswer(QuestionAnswerRecord answer) async {
    final completer = Completer<void>();
    _pendingRecords.add(completer);
    await completer.future;
    await super.recordAnswer(answer);
  }

  void completePendingRecords() {
    for (final completer in _pendingRecords) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }
}
