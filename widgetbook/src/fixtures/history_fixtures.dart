part of 'widgetbook_fixtures.dart';

final _historyDate = DateTime(2026, 9, 20);

AnswerHistorySection _historySection({
  required DateTime date,
  int entryCount = 3,
  bool includeMissingQuestion = false,
}) {
  return AnswerHistorySection(
    date: date,
    entries: [
      for (var index = 1; index <= entryCount; index += 1)
        AnswerHistoryEntry(
          answer: QuizAppFixtures.answerRecord(
            _question(index: index),
            correct: index.isEven,
            answeredAt: date.add(Duration(hours: 8 + index)),
          ),
          question: includeMissingQuestion && index == entryCount
              ? null
              : _question(index: index),
        ),
    ],
  );
}
