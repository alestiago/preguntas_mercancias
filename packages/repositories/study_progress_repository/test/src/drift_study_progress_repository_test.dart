import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  group('DriftStudyProgressRepository', () {
    late QuizDatabase database;
    late DriftStudyProgressRepository repository;

    DriftStudyProgressRepository repositoryOf(String bankId) =>
        DriftStudyProgressRepository(database, bankId: bankId);

    setUp(() {
      database = QuizDatabase(NativeDatabase.memory());
      repository = repositoryOf('bank');
    });

    // The repository doesn't own the database: the test opened it.
    tearDown(() async {
      await repository.close();
      await database.close();
    });

    test('keeps banks apart, even when question codes match', () async {
      final otherRepository = repositoryOf('other');
      QuestionAnswerRecord answer(QuestionOption selectedOption) {
        return QuestionAnswerRecord(
          questionCode: '1',
          section: 'A',
          selectedOption: selectedOption,
          correctOption: QuestionOption.a,
        );
      }

      await repository.recordAnswer(answer(QuestionOption.a));
      await otherRepository.recordAnswer(answer(QuestionOption.b));
      await otherRepository.recordAnswer(answer(QuestionOption.c));

      final progress = (await repository.loadSnapshot()).progressFor('1')!;
      final otherProgress = (await otherRepository.loadSnapshot()).progressFor(
        '1',
      )!;
      expect(progress.attempts, 1);
      expect(progress.lastAnswerWasCorrect, isTrue);
      expect(otherProgress.attempts, 2);
      expect(otherProgress.lastAnswerWasCorrect, isFalse);
      expect(
        (await repository.watchSnapshot().first).progressFor('1')!.attempts,
        1,
      );
      expect(
        (await otherRepository.watchAnswerHistory(limit: 10).first).items,
        hasLength(2),
      );

      await otherRepository.clear();

      expect((await otherRepository.loadSnapshot()).answeredQuestionCount, 0);
      expect((await repository.loadSnapshot()).answeredQuestionCount, 1);
      expect(
        (await repository.watchAnswerHistory(limit: 10).first).items,
        hasLength(1),
      );
    });

    test('records progress for a question', () async {
      final answeredAt = DateTime(2026, 8);

      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          answeredAt: answeredAt,
        ),
      );

      final snapshot = await repository.loadSnapshot();
      final progress = snapshot.progressFor('1A01001');

      expect(snapshot.answeredQuestionCount, 1);
      expect(snapshot.totalAttempts, 1);
      expect(progress?.lastSelectedOption, QuestionOption.b);
      expect(progress?.lastAnswerWasCorrect, isTrue);
      expect(progress?.attempts, 1);
      expect(progress?.correctAttempts, 1);
      expect(progress?.incorrectAttempts, 0);
      expect(progress?.firstAnsweredAt, answeredAt);
      expect(progress?.lastAnsweredAt, answeredAt);
    });

    test('updates aggregate progress on repeated answers', () async {
      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.a,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8),
        ),
      );
      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8, 1, 1),
        ),
      );

      final progress = (await repository.loadSnapshot()).progressFor('1A01001');

      expect(progress?.lastSelectedOption, QuestionOption.b);
      expect(progress?.lastAnswerWasCorrect, isTrue);
      expect(progress?.attempts, 2);
      expect(progress?.correctAttempts, 1);
      expect(progress?.incorrectAttempts, 1);
      expect(progress?.lastAnsweredAt, DateTime(2026, 8, 1, 1));
    });

    test('loads answer history with the most recent answer first', () async {
      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.a,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8, 1, 10),
        ),
      );
      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1B01001',
          section: '1B',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8, 1, 11),
        ),
      );

      final history = await repository.watchAnswerHistory(limit: 100).first;

      expect(history.items.map((answer) => answer.questionCode), [
        '1B01001',
        '1A01001',
      ]);
      expect(history.hasMore, isFalse);
    });

    test(
      'bounds history and orders equal timestamps by newest insert',
      () async {
        final answeredAt = DateTime(2026, 8, 1, 10);
        for (final code in ['1A01001', '1A01002', '1A01003']) {
          await repository.recordAnswer(
            QuestionAnswerRecord(
              questionCode: code,
              section: '1A',
              selectedOption: QuestionOption.a,
              correctOption: QuestionOption.b,
              answeredAt: answeredAt,
            ),
          );
        }

        final firstPrefix = await repository.watchAnswerHistory(limit: 2).first;
        final expandedPrefix = await repository
            .watchAnswerHistory(limit: 3)
            .first;

        expect(firstPrefix.items.map((answer) => answer.questionCode), [
          '1A01003',
          '1A01002',
        ]);
        expect(firstPrefix.hasMore, isTrue);
        expect(expandedPrefix.items.map((answer) => answer.questionCode), [
          '1A01003',
          '1A01002',
          '1A01001',
        ]);
        expect(expandedPrefix.hasMore, isFalse);
      },
    );

    test('filters history by question codes before bounding it', () async {
      for (final (code, hour) in [
        ('1A01001', 10),
        ('1A01002', 11),
        ('1A01003', 12),
        ('1A01001', 13),
      ]) {
        await repository.recordAnswer(
          QuestionAnswerRecord(
            questionCode: code,
            section: '1A',
            selectedOption: QuestionOption.a,
            correctOption: QuestionOption.b,
            answeredAt: DateTime(2026, 8, 1, hour),
          ),
        );
      }

      final firstPrefix = await repository
          .watchAnswerHistory(limit: 2, questionCodes: {'1A01001', '1A01002'})
          .first;
      final everything = await repository
          .watchAnswerHistory(limit: 10, questionCodes: {'1A01001', '1A01002'})
          .first;
      final nothing = await repository
          .watchAnswerHistory(limit: 10, questionCodes: {})
          .first;

      expect(firstPrefix.items.map((answer) => answer.answeredAt.hour), [
        13,
        11,
      ]);
      expect(firstPrefix.hasMore, isTrue);
      expect(everything.items.map((answer) => answer.questionCode), [
        '1A01001',
        '1A01002',
        '1A01001',
      ]);
      expect(everything.hasMore, isFalse);
      expect(nothing.items, isEmpty);
      expect(nothing.hasMore, isFalse);
    });

    test('rejects a non-positive history limit', () async {
      expect(
        () => repository.watchAnswerHistory(limit: 0),
        throwsArgumentError,
      );
    });

    test('watchSnapshot emits the current value and later writes', () async {
      final snapshotsFuture = repository.watchSnapshot().take(2).toList();
      await pumpEventQueue();

      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
        ),
      );
      final snapshots = await snapshotsFuture;

      expect(snapshots.first, const QuestionProgressSnapshot.empty());
      expect(snapshots.last.totalAttempts, 1);
    });

    test('late watchSnapshot subscribers receive the current value', () async {
      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
        ),
      );

      expect((await repository.watchSnapshot().first).totalAttempts, 1);
    });

    test('watchSnapshot observes writes through another repository', () async {
      final observingRepository = repositoryOf('bank');
      final snapshotsFuture = observingRepository
          .watchSnapshot()
          .take(2)
          .toList();
      await pumpEventQueue();

      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
        ),
      );
      final snapshots = await snapshotsFuture;

      expect(snapshots.first, const QuestionProgressSnapshot.empty());
      expect(snapshots.last.totalAttempts, 1);
    });

    test('watchAnswerHistory emits current history and later writes', () async {
      final historyFuture = repository
          .watchAnswerHistory(limit: 100)
          .take(2)
          .toList();
      await pumpEventQueue();

      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
        ),
      );
      final history = await historyFuture;

      expect(history.first.items, isEmpty);
      expect(history.last.items.single.questionCode, '1A01001');
    });

    test('keeps the exam session id of an answer', () async {
      await repository.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          examSessionId: 7,
        ),
      );

      final history = await repository.watchAnswerHistory(limit: 10).first;
      expect(history.items.single.examSessionId, 7);
    });
  });
}
