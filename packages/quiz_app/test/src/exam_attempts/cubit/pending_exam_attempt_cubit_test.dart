import 'package:exam_repository/exam_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_attempts/cubit/pending_exam_attempt_cubit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  final attempt = QuizAppFixtures.examAttempt(QuizAppFixtures.questions());

  PendingExamAttemptCubit cubitOf(ExamRepository repository) {
    final cubit = PendingExamAttemptCubit(examRepository: repository);
    addTearDown(cubit.close);
    return cubit;
  }

  test('watches the simulacro in progress', () async {
    final repository = FakeExamRepository.closedAfterTest();
    final cubit = cubitOf(repository);

    repository.examAttempt = attempt;
    await pumpEventQueue();

    expect(cubit.state, attempt);
  });

  group('loadForReplacing', () {
    test('reads the simulacro in progress as saved now', () async {
      final repository = FakeExamRepository.closedAfterTest()
        ..examAttempt = attempt;

      expect(await cubitOf(repository).loadForReplacing(), attempt);
    });

    test('gives none when it cannot be read', () async {
      final repository = _FailingExamRepository();
      addTearDown(repository.close);

      expect(await cubitOf(repository).loadForReplacing(), isNull);
    });
  });

  group('discard', () {
    test('discards the simulacro in progress', () async {
      final repository = FakeExamRepository.closedAfterTest()
        ..examAttempt = attempt;

      await cubitOf(repository).discard(attempt);

      expect(repository.examAttempt, isNull);
    });

    test('does not throw when discarding fails', () async {
      final repository = _FailingExamRepository();
      addTearDown(repository.close);

      await expectLater(cubitOf(repository).discard(attempt), completes);
    });
  });
}

/// Can't read or discard the simulacro in progress, as a broken database.
final class _FailingExamRepository extends FakeExamRepository {
  @override
  Future<ExamAttemptRecord?> loadExamAttempt() =>
      Future.error(StateError('No database.'));

  @override
  Future<void> discardExamAttempt(int id) =>
      Future.error(StateError('No database.'));
}
