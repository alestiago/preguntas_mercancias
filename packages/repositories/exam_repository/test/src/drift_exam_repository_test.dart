import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_database/quiz_database.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  group('DriftExamRepository', () {
    late QuizDatabase database;
    late DriftStudyProgressRepository studyProgress;
    late DriftExamRepository repository;

    DriftExamRepository repositoryOf(String bankId) =>
        DriftExamRepository(database, bankId: bankId);

    setUp(() {
      database = QuizDatabase(NativeDatabase.memory());
      studyProgress = DriftStudyProgressRepository(database, bankId: 'bank');
      repository = repositoryOf('bank');
    });

    // The repository doesn't own the database: the test opened it.
    tearDown(() async {
      await repository.close();
      await database.close();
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
        expect(await repository.loadExamAttempt(), isNull);
      });

      test('saves an attempt with an answer, in one transaction', () async {
        final saved = attempt(firstSelection: QuestionOption.a);

        await repository.recordExamAnswer(
          saved,
          recordAnswer: () => studyProgress.recordAnswer(answer()),
        );

        expect(await repository.loadExamAttempt(), saved);
        expect(
          (await studyProgress.watchAnswerHistory(limit: 10).first).items,
          [answer()],
        );
      });

      test('saves the scoring, draw and term definitions it follows', () async {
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
            termDefinitions: HiddenExamTermDefinitions(),
          ),
        );

        await repository.recordExamAnswer(
          saved,
          recordAnswer: () => studyProgress.recordAnswer(answer()),
        );

        expect((await repository.loadExamAttempt())!.settings, saved.settings);
      });

      test('saving replaces the attempt and any other of the bank', () async {
        await repository.saveExamAttempt(attempt(id: 1));
        await repository.saveExamAttempt(attempt(id: 1, currentPosition: 1));
        expect((await repository.loadExamAttempt())!.currentPosition, 1);

        await repository.saveExamAttempt(attempt(id: 2));

        expect((await repository.loadExamAttempt())!.id, 2);
      });

      test('discarding deletes the attempt but keeps its answers', () async {
        await repository.recordExamAnswer(
          attempt(),
          recordAnswer: () => studyProgress.recordAnswer(answer()),
        );

        await repository.discardExamAttempt(2);
        expect(await repository.loadExamAttempt(), isNotNull);
        await repository.discardExamAttempt(1);

        expect(await repository.loadExamAttempt(), isNull);
        expect(
          (await studyProgress.watchAnswerHistory(limit: 10).first).items,
          hasLength(1),
        );
      });

      test('finishing the simulacro deletes its attempt', () async {
        await repository.saveExamAttempt(attempt());

        await repository.recordExamResult(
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

        expect(await repository.loadExamAttempt(), isNull);
      });

      test('an answer is not saved when its attempt fails to save', () async {
        // The other bank's attempt holds id 1, so saving it here fails.
        await repositoryOf('other').saveExamAttempt(attempt());

        await expectLater(
          repository.recordExamAnswer(
            attempt(),
            recordAnswer: () => studyProgress.recordAnswer(answer()),
          ),
          throwsA(anything),
        );

        expect(
          await studyProgress.loadSnapshot(),
          isA<QuestionProgressSnapshot>().having(
            (snapshot) => snapshot.answeredQuestionCount,
            'answered',
            0,
          ),
        );
        expect(
          (await studyProgress.watchAnswerHistory(limit: 10).first).items,
          isEmpty,
        );
      });

      test('clearing simulacros deletes the attempt', () async {
        await repository.saveExamAttempt(attempt());

        await repository.clear();

        expect(await repository.loadExamAttempt(), isNull);
      });

      test('keeps banks apart', () async {
        final otherRepository = repositoryOf('other');
        await repository.saveExamAttempt(attempt(id: 1));
        await otherRepository.saveExamAttempt(attempt(id: 2));

        expect((await repository.loadExamAttempt())!.id, 1);
        expect((await otherRepository.loadExamAttempt())!.id, 2);
        await otherRepository.discardExamAttempt(1);
        expect(await repository.loadExamAttempt(), isNotNull);
      });

      test('watching emits the attempt, then every change', () async {
        final emissions = repository.watchExamAttempt().take(3).toList();
        await pumpEventQueue();
        await repository.saveExamAttempt(attempt());
        await pumpEventQueue();
        await repository.discardExamAttempt(1);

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
        await repository.recordExamResult(result(), questions: questions);

        final page = await repository.watchExamResults(limit: 10).first;
        expect(page.items, [result()]);
        expect(page.hasMore, isFalse);
        expect(await repository.loadExamResultQuestions(1), questions);
      });

      test('saves the settings the exam followed', () async {
        const settings = ExamResultSettings(
          presetName: 'Repaso rápido',
          questionCount: 10,
          feedback: ImmediateExamFeedback(),
          searchText: 'frenos',
        );
        await repository.recordExamResult(
          result(settings: settings),
          questions: questions,
        );

        final saved =
            (await repository.watchExamResults(limit: 10).first).items.single;
        expect(saved.settings, settings);
        expect(saved.settings.isOfficialExam, isFalse);
      });

      test('keeps its scoring, draw and term definitions, and scores with '
          'them', () async {
        const settings = ExamResultSettings(
          presetName: 'Con penalización',
          questionCount: 3,
          feedback: EndOfExamFeedback(),
          scoring: PointsExamScoring(correctPoints: 1, incorrectPoints: -0.33),
          draw: UnansweredFirstExamDraw(),
          termDefinitions: HiddenExamTermDefinitions(),
        );
        await repository.recordExamResult(
          result(settings: settings),
          questions: questions,
        );

        final saved =
            (await repository.watchExamResults(limit: 10).first).items.single;
        expect(saved.settings, settings);
        expect((saved.points, saved.maxPoints), (0.67, 3.0));
      });

      test('lists results newest finished first, bounded', () async {
        await repository.recordExamResult(
          result(id: 1, finishedAt: DateTime(2026, 12, 1)),
          questions: questions,
        );
        await repository.recordExamResult(
          result(id: 2, finishedAt: DateTime(2026, 12, 3)),
          questions: questions,
        );
        await repository.recordExamResult(
          result(id: 3, finishedAt: DateTime(2026, 12, 2)),
          questions: questions,
        );

        final page = await repository.watchExamResults(limit: 2).first;

        expect(page.items.map((result) => result.id), [2, 3]);
        expect(page.hasMore, isTrue);
      });

      test('rejects questions that do not match the counts', () async {
        expect(
          () => repository.recordExamResult(
            result(correctCount: 3, incorrectCount: 0, unansweredCount: 0),
            questions: questions,
          ),
          throwsArgumentError,
        );
        expect(
          (await repository.watchExamResults(limit: 10).first).items,
          isEmpty,
        );
      });

      test('rejects a non-positive limit', () {
        expect(() => repository.watchExamResults(limit: 0), throwsRangeError);
      });

      test('keeps banks apart and clears only its own bank', () async {
        final otherRepository = repositoryOf('other');
        await repository.recordExamResult(result(id: 1), questions: questions);
        await otherRepository.recordExamResult(
          result(id: 2),
          questions: questions,
        );

        expect(
          (await repository.watchExamResults(limit: 10).first).items.single.id,
          1,
        );
        expect(await repository.loadExamResultQuestions(2), isEmpty);

        await repository.clear();

        expect(
          (await repository.watchExamResults(limit: 10).first).items,
          isEmpty,
        );
        expect(await repository.loadExamResultQuestions(1), isEmpty);
        expect(await otherRepository.loadExamResultQuestions(2), questions);
      });

      test('watchExamResults emits current results and later ones', () async {
        final pagesFuture = repository
            .watchExamResults(limit: 10)
            .take(2)
            .toList();
        await pumpEventQueue();

        await repository.recordExamResult(result(), questions: questions);
        final pages = await pagesFuture;

        expect(pages.first.items, isEmpty);
        expect(pages.last.items, [result()]);
      });

      test('loads results by id, leaving out unknown ones', () async {
        final otherRepository = repositoryOf('other');
        await repository.recordExamResult(result(id: 1), questions: questions);
        await otherRepository.recordExamResult(
          result(id: 2),
          questions: questions,
        );

        expect(await repository.loadExamResultsByIds([1, 2, 3]), {
          1: result(id: 1),
        });
        expect(await repository.loadExamResultsByIds(const []), isEmpty);
      });
    });
  });
}
