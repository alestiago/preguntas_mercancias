part of 'widgetbook_fixtures.dart';

final _answeredAt = DateTime.utc(2026, 9, 20, 12, 30);

HomeData _homeProgress({
  required int correctCount,
  required int incorrectCount,
  required int unansweredCount,
}) {
  var index = 1;
  final questions = <Question>[];
  final progress = <String, QuestionProgress>{};
  void add(int count, {bool? correct}) {
    for (var added = 0; added < count; added += 1) {
      final question = _question(index: index++);
      questions.add(question);
      if (correct != null) {
        progress[question.code] = QuizAppFixtures.progress(
          question,
          correct: correct,
          answeredAt: _answeredAt,
        );
      }
    }
  }

  add(correctCount, correct: true);
  add(incorrectCount, correct: false);
  add(unansweredCount);
  return HomeData(
    catalog: QuestionCatalog(questions),
    progressSnapshot: QuestionProgressSnapshot(byQuestionCode: progress),
  );
}

List<SessionQuestionStatus> _sessionSegments({
  required int correctCount,
  required int incorrectCount,
  required int unansweredCount,
}) {
  return [
    ...List.filled(correctCount, SessionQuestionStatus.correct),
    ...List.filled(incorrectCount, SessionQuestionStatus.incorrect),
    ...List.filled(unansweredCount, SessionQuestionStatus.unanswered),
  ];
}

PracticeSummary _summary({
  required int correctCount,
  required int incorrectCount,
  required int unansweredCount,
  ExamScoring scoring = const PointsExamScoring(),
}) {
  var index = 1;
  PracticeSummaryQuestion next({bool? correct}) {
    final question = _question(index: index++);
    return PracticeSummaryQuestion.of(
      question,
      selectedOption: switch (correct) {
        true => question.correctOption,
        false => QuizAppFixtures.wrongOptionFor(question),
        null => null,
      },
    );
  }

  return PracticeSummary(
    questions: [
      for (var count = 0; count < correctCount; count += 1) next(correct: true),
      for (var count = 0; count < incorrectCount; count += 1)
        next(correct: false),
      for (var count = 0; count < unansweredCount; count += 1) next(),
    ],
    elapsedTime: const Duration(minutes: 32, seconds: 10),
    scoring: scoring,
    scoreRatio: scoring.scoreRatio(
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
    ),
  );
}
