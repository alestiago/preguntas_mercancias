import 'package:flutter_test/flutter_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

QuestionProgress _progress(String code, {required bool lastAnswerWasCorrect}) {
  final at = DateTime.utc(2026, 12, 9);
  return QuestionProgress(
    questionCode: code,
    section: '1A',
    lastSelectedOption: lastAnswerWasCorrect
        ? QuestionOption.a
        : QuestionOption.b,
    correctOption: QuestionOption.a,
    lastAnswerWasCorrect: lastAnswerWasCorrect,
    attempts: 2,
    correctAttempts: 1,
    incorrectAttempts: 1,
    firstAnsweredAt: at,
    lastAnsweredAt: at,
  );
}

void main() {
  final snapshot = QuestionProgressSnapshot(
    byQuestionCode: {
      'fixed': _progress('fixed', lastAnswerWasCorrect: true),
      'failed': _progress('failed', lastAnswerWasCorrect: false),
    },
  );

  test('answered codes are every question with progress', () {
    expect(snapshot.answeredCodes, {'fixed', 'failed'});
  });

  test('a mistake stops being one once answered correctly', () {
    expect(snapshot.mistakeCodes, {'failed'});
  });

  test('an empty progress favors nothing', () {
    const empty = QuestionProgressSnapshot.empty();
    expect(empty.answeredCodes, isEmpty);
    expect(empty.mistakeCodes, isEmpty);
  });

  group('drawCountsIn', () {
    final catalog = QuestionCatalog([
      for (final code in ['fixed', 'failed', 'new'])
        Question(
          code: code,
          section: '1A',
          prompt: 'Pregunta $code',
          answers: [
            for (final option in QuestionOption.values)
              QuestionAnswer(option: option, text: option.code),
          ],
          correctOption: QuestionOption.a,
        ),
    ]);

    test('counts every, unanswered and failed question of the bank', () {
      expect(
        snapshot.drawCountsIn(catalog),
        const ExamDrawCounts(all: 3, unanswered: 1, mistakes: 1),
      );
    });

    test('ignores progress of questions no longer in the bank', () {
      final gone = QuestionProgressSnapshot(
        byQuestionCode: {
          ...snapshot.byQuestionCode,
          'gone': _progress('gone', lastAnswerWasCorrect: false),
        },
      );

      expect(
        gone.drawCountsIn(catalog),
        const ExamDrawCounts(all: 3, unanswered: 1, mistakes: 1),
      );
    });

    test('gives the count of each draw', () {
      const counts = ExamDrawCounts(all: 3, unanswered: 2, mistakes: 1);

      expect(counts.of(const BalancedBySectionExamDraw()), 3);
      expect(counts.of(const UnansweredFirstExamDraw()), 2);
      expect(counts.of(const MistakesFirstExamDraw()), 1);
    });
  });
}
