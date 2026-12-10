import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_presets/cubit/exam_draw_counts_cubit.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  final [first, second] = QuizAppFixtures.questions();

  ExamDrawCountsCubit counting({
    QuestionCatalog? catalog,
    StudyProgressRepository? progressStore,
  }) {
    final cubit = ExamDrawCountsCubit(
      questionBank: testQuestionBank(
        catalog: catalog ?? QuestionCatalog([first, second]),
      ),
      studyProgressRepository:
          progressStore ?? FakeStudyProgressRepository.closedAfterTest(),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('starts loading', () {
    expect(counting().state, isA<AsyncLoading<ExamDrawCounts>>());
  });

  test('counts the questions each draw favors', () async {
    final progressStore = FakeStudyProgressRepository.closedAfterTest();
    await progressStore.recordAnswer(
      QuizAppFixtures.answerRecord(first, correct: false),
    );
    final cubit = counting(progressStore: progressStore);

    await cubit.load();

    expect(
      cubit.state,
      const AsyncData(ExamDrawCounts(all: 2, unanswered: 1, mistakes: 1)),
    );
  });

  test('fails when the progress fails to load', () async {
    final progressStore = _FailingSnapshotStore();
    addTearDown(progressStore.close);
    final cubit = counting(progressStore: progressStore);

    await cubit.load();

    expect(cubit.state, isA<AsyncFailure<ExamDrawCounts>>());
  });
}

final class _FailingSnapshotStore extends FakeStudyProgressRepository {
  @override
  Future<QuestionProgressSnapshot> loadSnapshot() =>
      Future.error(StateError('No database.'));
}
