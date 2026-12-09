import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_persistence/src/database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  group('DriftQuestionProgressStore', () {
    late QuizDatabase database;
    late DriftQuestionProgressStore store;

    setUp(() {
      database = QuizDatabase(NativeDatabase.memory());
      store = DriftQuestionProgressStore(database, bankId: 'bank');
    });

    tearDown(() => store.close());

    test('keeps banks apart, even when question codes match', () async {
      final otherStore = DriftQuestionProgressStore(database, bankId: 'other');
      QuestionAnswerRecord answer(QuestionOption selectedOption) {
        return QuestionAnswerRecord(
          questionCode: '1',
          section: 'A',
          selectedOption: selectedOption,
          correctOption: QuestionOption.a,
        );
      }

      await store.recordAnswer(answer(QuestionOption.a));
      await otherStore.recordAnswer(answer(QuestionOption.b));
      await otherStore.recordAnswer(answer(QuestionOption.c));

      final progress = (await store.loadSnapshot()).progressFor('1')!;
      final otherProgress = (await otherStore.loadSnapshot()).progressFor('1')!;
      expect(progress.attempts, 1);
      expect(progress.lastAnswerWasCorrect, isTrue);
      expect(otherProgress.attempts, 2);
      expect(otherProgress.lastAnswerWasCorrect, isFalse);
      expect((await store.watchSnapshot().first).progressFor('1')!.attempts, 1);
      expect(
        (await otherStore.watchAnswerHistory(limit: 10).first).items,
        hasLength(2),
      );

      await otherStore.clear();

      expect((await otherStore.loadSnapshot()).answeredQuestionCount, 0);
      expect((await store.loadSnapshot()).answeredQuestionCount, 1);
      expect(
        (await store.watchAnswerHistory(limit: 10).first).items,
        hasLength(1),
      );
    });

    test('records progress for a question', () async {
      final answeredAt = DateTime(2026, 8);

      await store.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          answeredAt: answeredAt,
        ),
      );

      final snapshot = await store.loadSnapshot();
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
      await store.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.a,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8),
        ),
      );
      await store.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8, 1, 1),
        ),
      );

      final progress = (await store.loadSnapshot()).progressFor('1A01001');

      expect(progress?.lastSelectedOption, QuestionOption.b);
      expect(progress?.lastAnswerWasCorrect, isTrue);
      expect(progress?.attempts, 2);
      expect(progress?.correctAttempts, 1);
      expect(progress?.incorrectAttempts, 1);
      expect(progress?.lastAnsweredAt, DateTime(2026, 8, 1, 1));
    });

    test('loads answer history with the most recent answer first', () async {
      await store.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.a,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8, 1, 10),
        ),
      );
      await store.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1B01001',
          section: '1B',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
          answeredAt: DateTime(2026, 8, 1, 11),
        ),
      );

      final history = await store.watchAnswerHistory(limit: 100).first;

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
          await store.recordAnswer(
            QuestionAnswerRecord(
              questionCode: code,
              section: '1A',
              selectedOption: QuestionOption.a,
              correctOption: QuestionOption.b,
              answeredAt: answeredAt,
            ),
          );
        }

        final firstPrefix = await store.watchAnswerHistory(limit: 2).first;
        final expandedPrefix = await store.watchAnswerHistory(limit: 3).first;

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
        await store.recordAnswer(
          QuestionAnswerRecord(
            questionCode: code,
            section: '1A',
            selectedOption: QuestionOption.a,
            correctOption: QuestionOption.b,
            answeredAt: DateTime(2026, 8, 1, hour),
          ),
        );
      }

      final firstPrefix = await store
          .watchAnswerHistory(limit: 2, questionCodes: {'1A01001', '1A01002'})
          .first;
      final everything = await store
          .watchAnswerHistory(limit: 10, questionCodes: {'1A01001', '1A01002'})
          .first;
      final nothing = await store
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
      expect(() => store.watchAnswerHistory(limit: 0), throwsArgumentError);
    });

    test('watchSnapshot emits the current value and later writes', () async {
      final snapshotsFuture = store.watchSnapshot().take(2).toList();
      await pumpEventQueue();

      await store.recordAnswer(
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
      await store.recordAnswer(
        QuestionAnswerRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
        ),
      );

      expect((await store.watchSnapshot().first).totalAttempts, 1);
    });

    test('watchSnapshot observes writes through another store', () async {
      final observingStore = DriftQuestionProgressStore(
        database,
        bankId: 'bank',
      );
      final snapshotsFuture = observingStore.watchSnapshot().take(2).toList();
      await pumpEventQueue();

      await store.recordAnswer(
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
      final historyFuture = store
          .watchAnswerHistory(limit: 100)
          .take(2)
          .toList();
      await pumpEventQueue();

      await store.recordAnswer(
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
    group('exam attempts', () {
      ExamAttemptRecord attempt({
        int id = 1,
        int currentPosition = 0,
        QuestionOption? firstSelection,
        ExamResultSettings settings = const ExamResultSettings(
          presetName: 'Repaso rápido',
          questionCount: 2,
          feedback: ImmediateExamFeedback(),
          searchText: 'frenos',
        ),
      }) {
        return ExamAttemptRecord(
          id: id,
          examId: 'quick',
          settings: settings,
          // Whole seconds: Drift stores times in seconds.
          startedAt: DateTime(2026, 12, 3, 9),
          updatedAt: DateTime(2026, 12, 3, 9, 5),
          elapsedTime: const Duration(minutes: 4, seconds: 30),
          currentPosition: currentPosition,
          questions: [
            ExamAttemptQuestionRecord(
              questionCode: '1A01001',
              section: '1A',
              answerOrder: const [
                QuestionOption.c,
                QuestionOption.a,
                QuestionOption.b,
                QuestionOption.d,
              ],
              selectedOption: firstSelection,
            ),
            ExamAttemptQuestionRecord(
              questionCode: '1B01001',
              section: '1B',
              answerOrder: QuestionOption.values,
            ),
          ],
        );
      }

      QuestionAnswerRecord answer() => QuestionAnswerRecord(
        questionCode: '1A01001',
        section: '1A',
        selectedOption: QuestionOption.a,
        correctOption: QuestionOption.a,
        answeredAt: DateTime(2026, 12, 3, 9, 1),
        examSessionId: 1,
      );

      test('has none at first', () async {
        expect(await store.loadExamAttempt(), isNull);
      });

      test('saves an attempt with an answer, in one transaction', () async {
        final saved = attempt(firstSelection: QuestionOption.a);

        await store.recordAnswer(answer(), examAttempt: saved);

        expect(await store.loadExamAttempt(), saved);
        expect((await store.watchAnswerHistory(limit: 10).first).items, [
          answer(),
        ]);
      });

      test('saves the scoring and draw it follows', () async {
        final saved = attempt(
          settings: const ExamResultSettings(
            presetName: 'Fallos',
            questionCount: 2,
            feedback: EndOfExamFeedback(),
            scoring: PointsExamScoring(
              correctPoints: 2,
              incorrectPoints: -0.5,
              unansweredPoints: -0.25,
            ),
            draw: MistakesFirstExamDraw(),
          ),
        );

        await store.recordAnswer(answer(), examAttempt: saved);

        expect((await store.loadExamAttempt())!.settings, saved.settings);
      });

      test('saving replaces the attempt and any other of the bank', () async {
        await store.saveExamAttempt(attempt(id: 1));
        await store.saveExamAttempt(attempt(id: 1, currentPosition: 1));
        expect((await store.loadExamAttempt())!.currentPosition, 1);

        await store.saveExamAttempt(attempt(id: 2));

        expect((await store.loadExamAttempt())!.id, 2);
      });

      test('discarding deletes the attempt but keeps its answers', () async {
        await store.recordAnswer(answer(), examAttempt: attempt());

        await store.discardExamAttempt(2);
        expect(await store.loadExamAttempt(), isNotNull);
        await store.discardExamAttempt(1);

        expect(await store.loadExamAttempt(), isNull);
        expect(
          (await store.watchAnswerHistory(limit: 10).first).items,
          hasLength(1),
        );
      });

      test('finishing the simulacro deletes its attempt', () async {
        await store.saveExamAttempt(attempt());

        await store.recordExamResult(
          ExamResultRecord(
            id: 1,
            examId: 'quick',
            settings: attempt().settings,
            startedAt: DateTime(2026, 12, 3, 9),
            finishedAt: DateTime(2026, 12, 3, 9, 10),
            elapsedTime: const Duration(minutes: 9),
            correctCount: 0,
            incorrectCount: 0,
            unansweredCount: 1,
            scoreRatio: 0,
          ),
          questions: const [
            ExamResultQuestionRecord(
              questionCode: '1A01001',
              section: '1A',
              selectedOption: null,
              correctOption: QuestionOption.a,
            ),
          ],
        );

        expect(await store.loadExamAttempt(), isNull);
      });

      test('clearing progress deletes the attempt', () async {
        await store.saveExamAttempt(attempt());

        await store.clear();

        expect(await store.loadExamAttempt(), isNull);
      });

      test('keeps banks apart', () async {
        final otherStore = DriftQuestionProgressStore(
          database,
          bankId: 'other',
          closeDatabase: () async {},
        );
        await store.saveExamAttempt(attempt(id: 1));
        await otherStore.saveExamAttempt(attempt(id: 2));

        expect((await store.loadExamAttempt())!.id, 1);
        expect((await otherStore.loadExamAttempt())!.id, 2);
        await otherStore.discardExamAttempt(1);
        expect(await store.loadExamAttempt(), isNotNull);
      });

      test('watching emits the attempt, then every change', () async {
        final emissions = store.watchExamAttempt().take(3).toList();
        await pumpEventQueue();
        await store.saveExamAttempt(attempt());
        await pumpEventQueue();
        await store.discardExamAttempt(1);

        expect(await emissions, [null, attempt(), null]);
      });
    });

    group('exam results', () {
      ExamResultRecord result({
        int id = 1,
        DateTime? finishedAt,
        int correctCount = 1,
        int incorrectCount = 1,
        int unansweredCount = 1,
        ExamResultSettings settings = const ExamResultSettings(
          questionCount: 30,
          feedback: EndOfExamFeedback(),
        ),
      }) {
        return ExamResultRecord(
          id: id,
          examId: 'simulacro',
          settings: settings,
          startedAt: DateTime(2026, 12, 2, 18),
          finishedAt: finishedAt ?? DateTime(2026, 12, 2, 18, 24),
          elapsedTime: const Duration(minutes: 24, seconds: 13),
          correctCount: correctCount,
          incorrectCount: incorrectCount,
          unansweredCount: unansweredCount,
          scoreRatio: 1 / 3,
        );
      }

      const questions = [
        ExamResultQuestionRecord(
          questionCode: '1A01001',
          section: '1A',
          selectedOption: QuestionOption.b,
          correctOption: QuestionOption.b,
        ),
        ExamResultQuestionRecord(
          questionCode: '1B01001',
          section: '1B',
          selectedOption: QuestionOption.a,
          correctOption: QuestionOption.c,
        ),
        ExamResultQuestionRecord(
          questionCode: '1C01001',
          section: '1C',
          selectedOption: null,
          correctOption: QuestionOption.d,
        ),
      ];

      test('saves a result and its questions in order', () async {
        await store.recordExamResult(result(), questions: questions);

        final page = await store.watchExamResults(limit: 10).first;
        expect(page.items, [result()]);
        expect(page.hasMore, isFalse);
        expect(await store.loadExamResultQuestions(1), questions);
      });

      test('saves the settings the exam followed', () async {
        const settings = ExamResultSettings(
          presetName: 'Repaso rápido',
          questionCount: 10,
          feedback: ImmediateExamFeedback(),
          searchText: 'frenos',
        );
        await store.recordExamResult(
          result(settings: settings),
          questions: questions,
        );

        final saved =
            (await store.watchExamResults(limit: 10).first).items.single;
        expect(saved.settings, settings);
        expect(saved.settings.isOfficialExam, isFalse);
      });

      test('keeps its scoring and draw, and scores with them', () async {
        const settings = ExamResultSettings(
          presetName: 'Con penalización',
          questionCount: 3,
          feedback: EndOfExamFeedback(),
          scoring: PointsExamScoring(correctPoints: 1, incorrectPoints: -0.33),
          draw: UnansweredFirstExamDraw(),
        );
        await store.recordExamResult(
          result(settings: settings),
          questions: questions,
        );

        final saved =
            (await store.watchExamResults(limit: 10).first).items.single;
        expect(saved.settings, settings);
        expect((saved.points, saved.maxPoints), (0.67, 3.0));
      });

      test('lists results newest finished first, bounded', () async {
        await store.recordExamResult(
          result(id: 1, finishedAt: DateTime(2026, 12, 1)),
          questions: questions,
        );
        await store.recordExamResult(
          result(id: 2, finishedAt: DateTime(2026, 12, 3)),
          questions: questions,
        );
        await store.recordExamResult(
          result(id: 3, finishedAt: DateTime(2026, 12, 2)),
          questions: questions,
        );

        final page = await store.watchExamResults(limit: 2).first;

        expect(page.items.map((result) => result.id), [2, 3]);
        expect(page.hasMore, isTrue);
      });

      test('rejects questions that do not match the counts', () async {
        expect(
          () => store.recordExamResult(
            result(correctCount: 3, incorrectCount: 0, unansweredCount: 0),
            questions: questions,
          ),
          throwsArgumentError,
        );
        expect((await store.watchExamResults(limit: 10).first).items, isEmpty);
      });

      test('rejects a non-positive limit', () {
        expect(() => store.watchExamResults(limit: 0), throwsRangeError);
      });

      test('keeps banks apart and clears only its own bank', () async {
        final otherStore = DriftQuestionProgressStore(
          database,
          bankId: 'other',
        );
        await store.recordExamResult(result(id: 1), questions: questions);
        await otherStore.recordExamResult(result(id: 2), questions: questions);

        expect(
          (await store.watchExamResults(limit: 10).first).items.single.id,
          1,
        );
        expect(await store.loadExamResultQuestions(2), isEmpty);

        await store.clear();

        expect((await store.watchExamResults(limit: 10).first).items, isEmpty);
        expect(await store.loadExamResultQuestions(1), isEmpty);
        expect(await otherStore.loadExamResultQuestions(2), questions);
      });

      test('watchExamResults emits current results and later ones', () async {
        final pagesFuture = store.watchExamResults(limit: 10).take(2).toList();
        await pumpEventQueue();

        await store.recordExamResult(result(), questions: questions);
        final pages = await pagesFuture;

        expect(pages.first.items, isEmpty);
        expect(pages.last.items, [result()]);
      });

      test('loads results by id, leaving out unknown ones', () async {
        final otherStore = DriftQuestionProgressStore(
          database,
          bankId: 'other',
        );
        await store.recordExamResult(result(id: 1), questions: questions);
        await otherStore.recordExamResult(result(id: 2), questions: questions);

        expect(await store.loadExamResultsByIds([1, 2, 3]), {1: result(id: 1)});
        expect(await store.loadExamResultsByIds(const []), isEmpty);
      });

      test('keeps the exam session id of an answer', () async {
        await store.recordAnswer(
          QuestionAnswerRecord(
            questionCode: '1A01001',
            section: '1A',
            selectedOption: QuestionOption.b,
            correctOption: QuestionOption.b,
            examSessionId: 7,
          ),
        );

        final history = await store.watchAnswerHistory(limit: 10).first;
        expect(history.items.single.examSessionId, 7);
      });
    });
  });
}
