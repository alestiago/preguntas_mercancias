import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/section_selection/cubit/section_selection_cubit.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  final catalog = QuestionCatalog(QuizAppFixtures.reviewQuestions());
  const sections = [
    QuestionSection(code: '1A', title: 'Derecho civil'),
    QuestionSection(code: '1B'),
  ];

  SectionSelectionCubit buildCubit(StudyProgressRepository store) {
    final cubit = SectionSelectionCubit(
      catalog: catalog,
      sections: sections,
      studyProgressRepository: store,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('summarizes every section together and each one', () async {
    final store = FakeStudyProgressRepository.closedAfterTest();
    await store.recordAnswer(
      QuizAppFixtures.answerRecord(
        QuizAppFixtures.reviewQuestions().first,
        correct: false,
      ),
    );
    final cubit = buildCubit(store)..watch();

    await waitUntil(() => cubit.state is AsyncData);
    final data = (cubit.state as AsyncData<SectionSelectionData>).value;

    expect(data.all.totalCount, 2);
    expect(data.all.needsReviewCount, 1);
    expect(data.all.unansweredCount, 1);
    expect(data.sections.map((progress) => progress.section), sections);
    expect(data.sections[0].summary.needsReviewCount, 1);
    expect(data.sections[0].summary.unansweredCount, 0);
    expect(data.sections[1].summary.needsReviewCount, 0);
    expect(data.sections[1].summary.unansweredCount, 1);
  });

  test('follows the progress as answers are recorded', () async {
    final store = FakeStudyProgressRepository.closedAfterTest();
    final cubit = buildCubit(store)..watch();
    await waitUntil(() => cubit.state is AsyncData);

    await store.recordAnswer(
      QuizAppFixtures.answerRecord(QuizAppFixtures.reviewQuestions().last),
    );

    await waitUntil(
      () => switch (cubit.state) {
        AsyncData(:final value) => value.all.masteredCount == 1,
        _ => false,
      },
    );
    final data = (cubit.state as AsyncData<SectionSelectionData>).value;
    expect(data.sections[1].summary.masteredCount, 1);
    expect(data.sections[1].summary.unansweredCount, 0);
  });

  test('fails when the progress fails, and watches again on retry', () async {
    final store = _FailingOnceProgressStore();
    addTearDown(store.close);
    final cubit = buildCubit(store);
    final errors = <Object>[];
    // The cubit reports the error too; keep it from failing the test.
    final subscription = cubit.stream.listen((_) {}, onError: errors.add);
    addTearDown(subscription.cancel);

    cubit.watch();
    await waitUntil(() => cubit.state is AsyncFailure);

    cubit.watch();
    await waitUntil(() => cubit.state is AsyncData);
    expect(store.watchCount, 2);
  });
}

/// A store whose first watch of the progress fails.
final class _FailingOnceProgressStore extends FakeStudyProgressRepository {
  var watchCount = 0;

  @override
  Stream<QuestionProgressSnapshot> watchSnapshot() {
    watchCount += 1;
    if (watchCount == 1) {
      return Stream.error(StateError('progress unavailable'));
    }
    return super.watchSnapshot();
  }
}
