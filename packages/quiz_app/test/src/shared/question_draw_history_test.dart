import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/shared/question_draw_history.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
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
}
