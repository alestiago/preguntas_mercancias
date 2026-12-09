import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/launch/practice_launch.dart';
import 'package:quiz_app/src/practice/session/practice_session_configuration.dart';
import 'package:quiz_app/src/practice/session/session_question_source.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  group('SessionQuestionRequest', () {
    test('is defensively immutable and validates requested size', () {
      final excludedCodes = <String>{'1A00001'};
      final request = SessionQuestionRequest(
        section: '1A',
        excludedQuestionCodes: excludedCodes,
        progressSnapshot: const QuestionProgressSnapshot.empty(),
        requestedSize: 10,
      );

      excludedCodes.add('1A00002');

      expect(request.excludedQuestionCodes, {'1A00001'});
      expect(
        () => request.excludedQuestionCodes.add('1A00003'),
        throwsUnsupportedError,
      );
      expect(
        () => SessionQuestionRequest(
          section: null,
          excludedQuestionCodes: const {},
          progressSnapshot: const QuestionProgressSnapshot.empty(),
          requestedSize: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('CatalogSessionQuestionSource', () {
    test(
      'uses current progress, section, exclusions, and requested size',
      () async {
        final questions = QuizAppFixtures.manyQuestions(5);
        final source = CatalogSessionQuestionSource(
          catalog: QuestionCatalog(questions),
          mode: PracticeMode.pending,
        );
        final progress = QuestionProgressSnapshot(
          byQuestionCode: {
            questions.first.code: _answeredProgress(questions.first),
          },
        );

        final batch = await source.load(
          SessionQuestionRequest(
            section: '1A',
            excludedQuestionCodes: {questions[1].code},
            progressSnapshot: progress,
            requestedSize: 2,
          ),
        );

        expect(batch.questions.map((question) => question.code), [
          questions[2].code,
          questions[3].code,
        ]);
        expect(batch.hasMore, isTrue);
      },
    );

    test('reports initial pending exhaustion accurately', () async {
      final questions = QuizAppFixtures.manyQuestions(2);
      final source = CatalogSessionQuestionSource(
        catalog: QuestionCatalog(questions),
        mode: PracticeMode.pending,
      );

      final batch = await source.load(
        SessionQuestionRequest(
          section: null,
          excludedQuestionCodes: const {},
          progressSnapshot: const QuestionProgressSnapshot.empty(),
          requestedSize: 10,
        ),
      );

      expect(batch.questions, questions);
      expect(batch.hasMore, isFalse);
    });

    test('returns a complete non-pending selection', () async {
      final questions = QuizAppFixtures.questions();
      final source = CatalogSessionQuestionSource(
        catalog: QuestionCatalog(questions),
        mode: PracticeMode.standard,
      );

      final batch = await source.load(
        SessionQuestionRequest(
          section: '1A',
          excludedQuestionCodes: const {},
          progressSnapshot: const QuestionProgressSnapshot.empty(),
          requestedSize: 1,
        ),
      );

      expect(batch.questions, questions);
      expect(batch.hasMore, isFalse);
    });

    test('accepts known sections and rejects unknown sections', () async {
      final source = CatalogSessionQuestionSource(
        catalog: QuestionCatalog(QuizAppFixtures.questions()),
        mode: PracticeMode.standard,
      );

      final batch = await source.load(
        SessionQuestionRequest(
          section: '1A',
          excludedQuestionCodes: const {},
          progressSnapshot: const QuestionProgressSnapshot.empty(),
          requestedSize: null,
        ),
      );

      expect(batch.questions, hasLength(2));
      await expectLater(
        source.load(
          SessionQuestionRequest(
            section: 'missing',
            excludedQuestionCodes: const {},
            progressSnapshot: const QuestionProgressSnapshot.empty(),
            requestedSize: null,
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  test(
    'fixed sources freeze their questions and are always complete',
    () async {
      final questions = QuizAppFixtures.questions();
      final source = FixedSessionQuestionSource(
        questions: questions,
        mode: PracticeMode.exam,
      );
      questions.clear();

      final batch = await source.load(
        SessionQuestionRequest(
          section: '9Z',
          excludedQuestionCodes: const {'1A01001'},
          progressSnapshot: const QuestionProgressSnapshot.empty(),
          requestedSize: 1,
        ),
      );

      expect(batch.questions, hasLength(2));
      expect(batch.hasMore, isFalse);
      expect(() => batch.questions.clear(), throwsUnsupportedError);
    },
  );

  group('PracticeLaunchFactory', () {
    test('builds matching sources for every mode', () {
      final catalog = QuestionCatalog(QuizAppFixtures.questions());
      final question = catalog.questions.first;
      final launches = [
        practiceLaunchFactory.standard(catalog: catalog, shuffleAnswers: false),
        practiceLaunchFactory.review(catalog: catalog, shuffleAnswers: false),
        practiceLaunchFactory.pending(
          catalog: catalog,
          shuffleAnswers: false,
          options: PendingPracticeOptions(
            initialQuestionCount: 2,
            initialQuestionCountsBySection: const {'1A': 2},
          ),
        ),
        practiceLaunchFactory.exam(
          exam: QuizAppFixtures.exam,
          questions: catalog.questions,
          shuffleAnswers: false,
        ),
        practiceLaunchFactory.singleQuestion(
          question: question,
          shuffleAnswers: false,
        ),
        practiceLaunchFactory.mistakeReview(
          questions: catalog.questions,
          shuffleAnswers: false,
        ),
      ];

      expect(
        launches.map((launch) => launch.configuration.mode),
        PracticeMode.values,
      );
      for (final launch in launches) {
        expect(launch.source.mode, launch.configuration.mode);
      }
    });

    test('rejects a mismatched configuration and source', () {
      final fixedSource = FixedSessionQuestionSource(
        questions: QuizAppFixtures.questions(),
        mode: PracticeMode.exam,
      );

      expect(
        () => PracticeLaunch(
          configuration: const PracticeSessionConfiguration.singleQuestion(),
          source: fixedSource,
        ),
        throwsArgumentError,
      );
    });
  });
}

QuestionProgress _answeredProgress(Question question) {
  final answeredAt = DateTime.utc(2026);
  return QuestionProgress(
    questionCode: question.code,
    section: question.section,
    lastSelectedOption: question.correctOption,
    correctOption: question.correctOption,
    lastAnswerWasCorrect: true,
    attempts: 1,
    correctAttempts: 1,
    incorrectAttempts: 0,
    firstAnsweredAt: answeredAt,
    lastAnsweredAt: answeredAt,
  );
}
