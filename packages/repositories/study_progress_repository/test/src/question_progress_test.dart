import 'package:flutter_test/flutter_test.dart';
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

void main() {
  group('QuestionProgress.afterAnswer', () {
    QuestionAnswerRecord answer(QuestionOption selected, DateTime at) {
      return QuestionAnswerRecord(
        questionCode: '1A01001',
        section: '1A',
        selectedOption: selected,
        correctOption: QuestionOption.b,
        answeredAt: at,
      );
    }

    final first = DateTime(2026, 8, 1);
    final second = DateTime(2026, 8, 2);

    test('starts the progress of a first answer', () {
      final progress = QuestionProgress.afterAnswer(
        answer(QuestionOption.a, first),
      );

      expect(
        progress,
        QuestionProgress(
          questionCode: '1A01001',
          section: '1A',
          lastSelectedOption: QuestionOption.a,
          correctOption: QuestionOption.b,
          lastAnswerWasCorrect: false,
          attempts: 1,
          correctAttempts: 0,
          incorrectAttempts: 1,
          firstAnsweredAt: first,
          lastAnsweredAt: first,
        ),
      );
    });

    test('adds a later answer and keeps the first time', () {
      final previous = QuestionProgress.afterAnswer(
        answer(QuestionOption.a, first),
      );

      final progress = QuestionProgress.afterAnswer(
        answer(QuestionOption.b, second),
        previous: previous,
      );

      expect(progress.lastSelectedOption, QuestionOption.b);
      expect(progress.lastAnswerWasCorrect, isTrue);
      expect(progress.attempts, 2);
      expect(progress.correctAttempts, 1);
      expect(progress.incorrectAttempts, 1);
      expect(progress.firstAnsweredAt, first);
      expect(progress.lastAnsweredAt, second);
    });
  });
}
