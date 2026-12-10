import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/home/bloc/home_bloc.dart';
import 'package:quiz_app/src/practice/launch/practice_launch.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';
import 'package:quiz_app/src/practice/session/session_question_source.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  final [first, second, _] = QuizAppFixtures.homeQuestions();

  group('HomeBloc', () {
    late FakeStudyProgressRepository progressStore;

    setUp(() {
      progressStore = FakeStudyProgressRepository.closedAfterTest();
    });

    blocTest<HomeBloc, HomeState>(
      'loads overall progress counts from the question bank and store',
      setUp: () async {
        await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
        await progressStore.recordAnswer(
          QuizAppFixtures.answerRecord(second, correct: false),
        );
      },
      build: () => _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: progressStore,
      ),
      act: (bloc) => bloc.add(const HomeStarted()),
      expect: () => [
        isA<AsyncLoading<HomeData>>(),
        _loaded(
          isA<HomeData>()
              .having(
                (state) => state.totalQuestionCount,
                'total question count',
                3,
              )
              .having(
                (state) => state.correctQuestionCount,
                'correct question count',
                1,
              )
              .having(
                (state) => state.incorrectQuestionCount,
                'incorrect question count',
                1,
              )
              .having(
                (state) => state.unansweredQuestionCount,
                'unanswered question count',
                1,
              ),
        ),
      ],
    );

    test('refreshes progress without reloading questions', () async {
      var loadCount = 0;
      final bloc = _homeBloc(
        loadQuestionCatalog: () async {
          loadCount += 1;
          return QuestionCatalog(QuizAppFixtures.homeQuestions());
        },
        studyProgressRepository: progressStore,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForLoaded(bloc);
      bloc.add(const HomeStarted());
      await loadedFuture;

      final refreshedFuture = _waitForLoaded(
        bloc,
        (state) => state.progressSnapshot.totalAttempts == 2,
      );
      await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
      await progressStore.recordAnswer(
        QuizAppFixtures.answerRecord(second, correct: false),
      );

      final refreshed = await refreshedFuture;

      expect(loadCount, 1);
      expect(refreshed.totalQuestionCount, 3);
      expect(refreshed.correctQuestionCount, 1);
      expect(refreshed.incorrectQuestionCount, 1);
      expect(refreshed.unansweredQuestionCount, 1);
    });

    test('HomeData is defensively immutable and value comparable', () {
      final questions = QuizAppFixtures.homeQuestions();
      final state = HomeData(
        catalog: QuestionCatalog(questions),
        progressSnapshot: const QuestionProgressSnapshot.empty(),
      );
      final equalState = HomeData(
        catalog: QuestionCatalog(QuizAppFixtures.homeQuestions()),
        progressSnapshot: const QuestionProgressSnapshot.empty(),
      );

      questions.clear();

      expect(state.questions, hasLength(3));
      expect(() => state.questions.clear(), throwsUnsupportedError);
      expect(state, equalState);
      expect(state.hashCode, equalState.hashCode);
    });

    test('keeps dashboard counts aligned with session selections', () async {
      await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
      await progressStore.recordAnswer(
        QuizAppFixtures.answerRecord(second, correct: false),
      );
      await progressStore.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '9Z99999',
          section: '9Z',
          selectedOption: QuestionOption.a,
          correctOption: QuestionOption.b,
        ),
      );
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: progressStore,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForLoaded(bloc);
      bloc.add(const HomeStarted());
      final loaded = await loadedFuture;
      final reviewLaunch = practiceLaunchFactory.review(
        catalog: loaded.catalog,
        shuffleAnswers: false,
      );
      final pendingLaunch = practiceLaunchFactory.pending(
        catalog: loaded.catalog,
        shuffleAnswers: false,
        options: PendingPracticeOptions(
          initialQuestionCount: loaded.unansweredQuestionCount,
          initialQuestionCountsBySection: loaded.pendingQuestionCountsBySection,
        ),
      );
      final reviewBatch = await reviewLaunch.source.load(
        SessionQuestionRequest(
          section: null,
          excludedQuestionCodes: const {},
          progressSnapshot: loaded.progressSnapshot,
          requestedSize: null,
        ),
      );
      final pendingBatch = await pendingLaunch.source.load(
        SessionQuestionRequest(
          section: null,
          excludedQuestionCodes: const {},
          progressSnapshot: loaded.progressSnapshot,
          requestedSize: pendingLaunch.configuration.pendingOptions!.batchSize,
        ),
      );

      expect(loaded.totalQuestionCount, 3);
      expect(loaded.incorrectQuestionCount, reviewBatch.questions.length);
      expect(loaded.unansweredQuestionCount, pendingBatch.questions.length);
      expect(loaded.pendingQuestionCountsBySection, {'1A': 1});
      expect(
        pendingLaunch.configuration.pendingOptions!.initialQuestionCount,
        pendingBatch.questions.length,
      );
      expect(
        pendingLaunch
            .configuration
            .pendingOptions!
            .initialQuestionCountsBySection,
        {'1A': 1},
      );
      expect(pendingLaunch.configuration.shuffleAnswers, isFalse);
      expect(reviewBatch.questions.map((question) => question.code), [
        '1A01002',
      ]);
      expect(pendingBatch.questions.map((question) => question.code), [
        '1A01003',
      ]);
    });

    test('updates when progress changes without a manual refresh', () async {
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: progressStore,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForLoaded(bloc);
      bloc.add(const HomeStarted());
      await loadedFuture;

      final updatedFuture = _waitForLoaded(
        bloc,
        (state) => state.progressSnapshot.totalAttempts == 1,
      );
      await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
      final updated = await updatedFuture;

      expect(updated.correctQuestionCount, 1);
      expect(updated.incorrectQuestionCount, 0);
      expect(updated.unansweredQuestionCount, 2);
    });

    blocTest<HomeBloc, HomeState>(
      'keeps a question correct after a later incorrect attempt',
      setUp: () async {
        await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
        await progressStore.recordAnswer(
          QuizAppFixtures.answerRecord(first, correct: false),
        );
      },
      build: () => _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: progressStore,
      ),
      act: (bloc) => bloc.add(const HomeStarted()),
      expect: () => [
        isA<AsyncLoading<HomeData>>(),
        _loaded(
          isA<HomeData>()
              .having(
                (state) => state.correctQuestionCount,
                'correct question count',
                1,
              )
              .having(
                (state) => state.incorrectQuestionCount,
                'incorrect question count',
                0,
              )
              .having(
                (state) => state.unansweredQuestionCount,
                'unanswered question count',
                2,
              ),
        ),
      ],
    );

    test('a retry while the bank loads shares that load', () async {
      final pendingLoads = <Completer<QuestionCatalog>>[];
      final bloc = _homeBloc(
        loadQuestionCatalog: () {
          final completer = Completer<QuestionCatalog>();
          pendingLoads.add(completer);
          return completer.future;
        },
        studyProgressRepository: progressStore,
      );
      addTearDown(bloc.close);

      bloc.add(const HomeStarted());
      await waitUntil(() => pendingLoads.length == 1);
      bloc.add(const HomeRetried());
      await pumpEventQueue();
      final loaded = _waitForLoaded(
        bloc,
        (state) => state.questions.isNotEmpty,
      );
      pendingLoads.single.complete(
        QuestionCatalog(QuizAppFixtures.homeQuestions()),
      );

      expect((await loaded).questions, hasLength(3));
      expect(pendingLoads, hasLength(1));
    });

    test('initializes progress from the watch stream only', () async {
      final watchOnlyStore = _WatchOnlyQuestionProgressStore();
      addTearDown(watchOnlyStore.close);
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: watchOnlyStore,
      );
      addTearDown(bloc.close);

      final loadedFuture = _waitForLoaded(bloc);
      bloc.add(const HomeStarted());
      final loaded = await loadedFuture;

      expect(loaded.progressSnapshot, const QuestionProgressSnapshot.empty());
    });

    test('surfaces progress observation errors', () async {
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: progressStore,
      );
      addTearDown(bloc.close);
      final loadedFuture = _waitForLoaded(bloc);
      bloc.add(const HomeStarted());
      await loadedFuture;

      final failureFuture = firstWithin(
        bloc.stream,
        (state) => state is AsyncFailure<HomeData>,
      );
      final error = StateError('Progress watch failed.');
      progressStore.emitSnapshotError(error);

      expect(await failureFuture, AsyncFailure<HomeData>(error));
    });

    test('cancels progress observation when closed', () async {
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: progressStore,
      );
      final loadedFuture = _waitForLoaded(bloc);
      bloc.add(const HomeStarted());
      final loaded = await loadedFuture;

      await bloc.close();
      await progressStore.recordAnswer(QuizAppFixtures.answerRecord(first));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, AsyncData(loaded));
    });
  });

  group('indexing for search', () {
    test('starts once the bank loads, in the background', () async {
      final questionSearch = FakeQuestionSearch.closedAfterTest();
      final glossarySearch = FakeGlossarySearch.closedAfterTest();
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        loadGlossary: () async => QuizAppFixtures.glossary(),
        studyProgressRepository: FakeStudyProgressRepository.closedAfterTest(),
        questionSearch: questionSearch,
        glossarySearch: glossarySearch,
      );
      addTearDown(bloc.close);
      expect(questionSearch.ensureIndexedCallCount, 0);

      bloc.add(const HomeStarted());
      await bloc.stream.firstWhere((state) => state is AsyncData);

      expect(questionSearch.ensureIndexedCallCount, 1);
      expect(glossarySearch.ensureIndexedCallCount, 1);
    });

    test('skips an empty glossary', () async {
      final glossarySearch = FakeGlossarySearch.closedAfterTest();
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: FakeStudyProgressRepository.closedAfterTest(),
        glossarySearch: glossarySearch,
      );
      addTearDown(bloc.close);

      bloc.add(const HomeStarted());
      await bloc.stream.firstWhere((state) => state is AsyncData);

      expect(glossarySearch.ensureIndexedCallCount, 0);
    });

    test('a failed indexing does not fail home', () async {
      final questionSearch = FakeQuestionSearch.closedAfterTest()
        ..indexError = StateError('Index failed.');
      final bloc = _homeBloc(
        loadQuestionCatalog: () async =>
            QuestionCatalog(QuizAppFixtures.homeQuestions()),
        studyProgressRepository: FakeStudyProgressRepository.closedAfterTest(),
        questionSearch: questionSearch,
      );
      addTearDown(bloc.close);

      bloc.add(const HomeStarted());
      final loaded = await bloc.stream.firstWhere(
        (state) => state is! AsyncLoading,
      );
      await pumpEventQueue();

      expect(loaded, isA<AsyncData<HomeData>>());
      expect(bloc.state, isA<AsyncData<HomeData>>());
    });
  });
}

Matcher _loaded(Matcher data) {
  return isA<AsyncData<HomeData>>().having(
    (state) => state.value,
    'value',
    data,
  );
}

Future<HomeData> _waitForLoaded(
  HomeBloc bloc, [
  bool Function(HomeData data)? predicate,
]) async {
  final state = await firstWithin(
    bloc.stream,
    (state) =>
        state is AsyncData<HomeData> && (predicate?.call(state.value) ?? true),
    describeCurrent: () => bloc.state,
  );
  return state.valueOrNull!;
}

final class _WatchOnlyQuestionProgressStore
    extends FakeStudyProgressRepository {
  @override
  Future<QuestionProgressSnapshot> loadSnapshot() {
    throw StateError('HomeBloc must initialize from watchSnapshot().');
  }
}

/// A [HomeBloc] over a bank that loads with [loadQuestionCatalog], and fake
/// searches closed after the test.
HomeBloc _homeBloc({
  required Future<QuestionCatalog> Function() loadQuestionCatalog,
  required StudyProgressRepository studyProgressRepository,
  Future<Glossary> Function()? loadGlossary,
  QuestionSearch? questionSearch,
  GlossarySearch? glossarySearch,
}) {
  final bank = QuestionBankRepository(
    loadCatalog: loadQuestionCatalog,
    loadGlossary: loadGlossary ?? () async => Glossary.empty,
  );
  addTearDown(bank.close);
  return HomeBloc(
    questionBank: bank,
    studyProgressRepository: studyProgressRepository,
    searchRepository: testSearchRepository(
      questions: questionSearch,
      glossary: glossarySearch,
    ),
  );
}
