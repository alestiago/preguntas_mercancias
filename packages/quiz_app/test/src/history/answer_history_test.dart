import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/history/answer_history.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

void main() {
  late FakeExamRepository store;
  late FakeStudyProgressRepository studyProgress;
  final questions = QuizAppFixtures.questions();
  final [first, second] = questions;

  setUp(() {
    store = FakeExamRepository.closedAfterTest();
    studyProgress = FakeStudyProgressRepository.closedAfterTest();
  });

  Future<void> answer(
    Question? question,
    QuestionOption option, {
    required DateTime at,
    int? examSessionId,
  }) {
    return studyProgress.recordAnswer(
      QuestionAnswerRecord(
        questionCode: question?.code ?? 'missing',
        section: question?.section ?? '1A',
        selectedOption: option,
        correctOption: question?.correctOption ?? QuestionOption.a,
        answeredAt: at,
        examSessionId: examSessionId,
      ),
    );
  }

  Future<List<AnswerHistoryEntry>> firstPage({int limit = 100}) async {
    final page = await watchAnswerHistory(
      studyProgress,
      store,
      QuestionCatalog(questions),
      limit: limit,
    ).first;
    return page.items;
  }

  group('watchAnswerHistory', () {
    test('gives each answer its question, or null when it is gone', () async {
      await answer(first, QuestionOption.b, at: DateTime(2026, 8, 1, 10));
      await answer(null, QuestionOption.c, at: DateTime(2026, 8, 2, 11));

      final entries = await firstPage();

      expect(entries.map((entry) => entry.question), [null, first]);
    });

    test('gives an answer its simulacro only when it was finished', () async {
      final result = await QuizAppFixtures.saveExamResult(
        store,
        questions: questions,
        examId: QuizAppFixtures.exam.id,
        startedAt: DateTime.fromMicrosecondsSinceEpoch(1),
      );
      final at = DateTime(2026, 12, 2, 18);
      await answer(first, first.correctOption, at: at, examSessionId: 1);
      await answer(second, second.correctOption, at: at, examSessionId: 2);

      final entries = await firstPage();

      expect(entries.map((entry) => entry.examResult), [null, result]);
    });

    test('tells when more answers follow the limit', () async {
      for (var hour = 10; hour < 13; hour += 1) {
        await answer(first, QuestionOption.a, at: DateTime(2026, 8, 1, hour));
      }

      final page = await watchAnswerHistory(
        studyProgress,
        store,
        QuestionCatalog(questions),
        limit: 2,
      ).first;

      expect(page.items, hasLength(2));
      expect(page.hasMore, isTrue);
    });
  });

  group('groupAnswerHistoryByDay', () {
    test('groups newest day first', () async {
      await answer(first, QuestionOption.b, at: DateTime(2026, 8, 1, 10));
      await answer(second, QuestionOption.b, at: DateTime(2026, 8, 2, 11));

      final sections = groupAnswerHistoryByDay(await firstPage());

      expect(sections.map((section) => section.date), [
        DateTime(2026, 8, 2),
        DateTime(2026, 8, 1),
      ]);
    });

    test('groups UTC answer instants by their local calendar date', () async {
      final answeredAt = DateTime.utc(2026, 8, 2, 23, 30);
      final local = answeredAt.toLocal();
      await answer(first, QuestionOption.b, at: answeredAt);

      final section = groupAnswerHistoryByDay(await firstPage()).single;

      expect(section.date, DateTime(local.year, local.month, local.day));
    });
  });

  test('a finished simulacro folds into one row', () async {
    // A finished simulacro (id 1), an abandoned one (id 2), and practice.
    await QuizAppFixtures.saveExamResult(
      store,
      questions: questions,
      examId: QuizAppFixtures.exam.id,
      startedAt: DateTime.fromMicrosecondsSinceEpoch(1),
    );
    final at = DateTime(2026, 12, 2, 18);
    Future<void> answerAt(
      int minute,
      Question question,
      QuestionOption option, [
      int? examSessionId,
    ]) => answer(
      question,
      option,
      at: at.add(Duration(minutes: minute)),
      examSessionId: examSessionId,
    );
    await answerAt(1, first, first.correctOption, 1);
    await answerAt(2, second, QuizAppFixtures.wrongOptionFor(second), 1);
    await answerAt(3, first, QuizAppFixtures.wrongOptionFor(first), 2);
    await answerAt(4, second, second.correctOption);

    final section = groupAnswerHistoryByDay(await firstPage()).single;

    expect(section.entries, hasLength(4));
    expect(section.items, [
      isA<AnswerHistoryEntry>().having(
        (entry) => entry.answer.examSessionId,
        'examSessionId',
        isNull,
      ),
      isA<AnswerHistoryEntry>().having(
        (entry) => entry.answer.examSessionId,
        'examSessionId',
        2,
      ),
      isA<AnswerHistoryExamGroup>()
          .having((group) => group.result.id, 'result.id', 1)
          .having((group) => group.entries, 'entries', hasLength(2)),
    ]);
  });
}
