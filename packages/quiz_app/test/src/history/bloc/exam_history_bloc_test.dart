import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/history/bloc/exam_history_bloc.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  group('ExamHistoryBloc', () {
    late FakeQuestionProgressStore store;

    setUp(() => store = FakeQuestionProgressStore());
    tearDown(() => store.close());

    Future<void> saveExams(int count) async {
      for (var index = 0; index < count; index += 1) {
        await saveExamResult(
          store,
          questions: buildQuestions(),
          examId: testExam.id,
          startedAt: DateTime(2026, 12, 1 + index),
        );
      }
    }

    blocTest<ExamHistoryBloc, ExamHistoryState>(
      'is empty without saved simulacros',
      build: () => ExamHistoryBloc(questionProgressStore: store),
      expect: () => [const ExamHistoryEmpty()],
    );

    blocTest<ExamHistoryBloc, ExamHistoryState>(
      'lists saved simulacros newest first, one page at a time',
      setUp: () => saveExams(3),
      build: () => ExamHistoryBloc(questionProgressStore: store, pageSize: 2),
      act: (bloc) async {
        await bloc.stream.firstWhere((state) => state is ExamHistoryLoaded);
        bloc.add(const ExamHistoryMoreRequested());
      },
      expect: () => [
        isA<ExamHistoryLoaded>()
            .having(
              (state) => state.results.map((result) => result.startedAt.day),
              'days',
              [3, 2],
            )
            .having((state) => state.hasMore, 'hasMore', isTrue),
        isA<ExamHistoryLoaded>().having(
          (state) => state.isLoadingMore,
          'isLoadingMore',
          isTrue,
        ),
        isA<ExamHistoryLoaded>()
            .having((state) => state.results, 'results', hasLength(3))
            .having((state) => state.hasMore, 'hasMore', isFalse),
      ],
    );

    blocTest<ExamHistoryBloc, ExamHistoryState>(
      'shows a simulacro saved while it is open',
      build: () => ExamHistoryBloc(questionProgressStore: store),
      act: (bloc) async {
        await bloc.stream.first;
        await pumpEventQueue();
        await saveExams(1);
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        const ExamHistoryEmpty(),
        isA<ExamHistoryLoaded>().having(
          (state) => state.results,
          'results',
          hasLength(1),
        ),
      ],
    );

    blocTest<ExamHistoryBloc, ExamHistoryState>(
      'fails on a storage error, then retries',
      build: () => ExamHistoryBloc(questionProgressStore: store),
      act: (bloc) async {
        await bloc.stream.first;
        await pumpEventQueue();
        store.emitSnapshotError(StateError('Disk error.'));
        await pumpEventQueue();
        bloc.add(const ExamHistoryRetried());
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        const ExamHistoryEmpty(),
        isA<ExamHistoryFailure>(),
        const ExamHistoryLoading(),
        const ExamHistoryEmpty(),
      ],
      errors: () => [isA<StateError>()],
    );
  });
}
