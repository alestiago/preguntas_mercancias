import 'package:bloc_test/bloc_test.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/history/cubit/exam_result_cubit.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  group('ExamResultCubit', () {
    late FakeQuestionProgressStore store;
    late ExamResultRecord result;

    setUp(() async {
      store = FakeQuestionProgressStore();
      result = await QuizAppFixtures.saveExamResult(
        store,
        questions: _questions.take(3).toList(),
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime(2026, 12, 2, 18),
      );
    });

    tearDown(() => store.close());

    blocTest<ExamResultCubit, AsyncState<PracticeSummary>>(
      'rebuilds the summary with its frozen score',
      build: () => ExamResultCubit(
        questionProgressStore: store,
        catalog: QuestionCatalog(_questions.take(2)),
        result: result,
      ),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<AsyncData<PracticeSummary>>().having(
          (state) => state.value,
          'summary',
          isA<PracticeSummary>()
              .having((s) => s.scoreRatio, 'scoreRatio', result.scoreRatio)
              .having((s) => s.elapsedTime, 'elapsedTime', result.elapsedTime)
              .having(
                (s) => s.questions.map((question) => question.question),
                'questions',
                // The third question is no longer in the catalog.
                [_questions[0], _questions[1], null],
              ),
        ),
      ],
    );

    blocTest<ExamResultCubit, AsyncState<PracticeSummary>>(
      'fails when its questions cannot load',
      build: () => ExamResultCubit(
        questionProgressStore: _FailingStore(),
        catalog: QuestionCatalog(_questions),
        result: result,
      ),
      act: (cubit) => cubit.load(),
      expect: () => [isA<AsyncFailure<PracticeSummary>>()],
      errors: () => [isA<StateError>()],
    );
  });
}

final _questions = QuizAppFixtures.simulacroQuestions();

final class _FailingStore extends FakeQuestionProgressStore {
  @override
  Future<List<ExamResultQuestionRecord>> loadExamResultQuestions(
    int examResultId,
  ) {
    throw StateError('Disk error.');
  }
}
