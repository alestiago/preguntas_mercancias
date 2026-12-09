import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_app/src/practice/summary/widgets/exam_score_header.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

/// One correct, one incorrect and one unanswered question.
PracticeSummary _summary(ExamScoring scoring) {
  final [correct, incorrect, unanswered] = QuizAppFixtures.manyQuestions(3);
  return PracticeSummary(
    questions: [
      PracticeSummaryQuestion.of(
        correct,
        selectedOption: correct.correctOption,
      ),
      PracticeSummaryQuestion.of(
        incorrect,
        selectedOption: QuizAppFixtures.wrongOptionFor(incorrect),
      ),
      PracticeSummaryQuestion.of(unanswered, selectedOption: null),
    ],
    elapsedTime: const Duration(minutes: 2, seconds: 5),
    scoring: scoring,
    scoreRatio: scoring.scoreRatio(
      correctCount: 1,
      incorrectCount: 1,
      unansweredCount: 1,
    ),
  );
}

Future<void> _pump(WidgetTester tester, ExamScoring scoring) {
  return tester.pumpLocalizedPage(
    Scaffold(body: ExamScoreHeader(summary: _summary(scoring))),
  );
}

Finder _within(Key key, String text) =>
    find.descendant(of: find.byKey(key), matching: find.text(text));

void main() {
  const penalty = PointsExamScoring(incorrectPoints: -0.25);

  testWidgets('shows the points out of the most, the percentage and time', (
    tester,
  ) async {
    await _pump(tester, penalty);

    expect(find.text('0,75 de 3 puntos', findRichText: true), findsOneWidget);
    expect(find.text('25% · Tiempo empleado: 02:05'), findsOneWidget);
  });

  testWidgets('counts each kind of answer with the points it added', (
    tester,
  ) async {
    await _pump(tester, penalty);

    expect(_within(ExamScoreHeader.correctKey, 'Aciertos'), findsOneWidget);
    expect(_within(ExamScoreHeader.correctKey, '1'), findsOneWidget);
    expect(_within(ExamScoreHeader.correctKey, '+1'), findsOneWidget);
    expect(_within(ExamScoreHeader.incorrectKey, 'Fallos'), findsOneWidget);
    expect(_within(ExamScoreHeader.incorrectKey, '−0,25'), findsOneWidget);
    expect(_within(ExamScoreHeader.unansweredKey, 'En blanco'), findsOneWidget);
  });

  testWidgets('leaves out points that change nothing', (tester) async {
    await _pump(tester, penalty);

    expect(
      find.descendant(
        of: find.byKey(ExamScoreHeader.unansweredKey),
        matching: find.byType(Text),
      ),
      findsNWidgets(2),
      reason: 'Only "En blanco" and its count.',
    );
  });

  testWidgets('colors what adds green and what takes away red', (tester) async {
    await _pump(tester, penalty);

    final added = tester.widget<Text>(
      _within(ExamScoreHeader.correctKey, '+1'),
    );
    final takenAway = tester.widget<Text>(
      _within(ExamScoreHeader.incorrectKey, '−0,25'),
    );
    expect(added.style?.color, QuizAppFixtures.theme.colors.onCorrectContainer);
    expect(
      takenAway.style?.color,
      QuizAppFixtures.theme.colors.onIncorrectContainer,
    );
  });

  testWidgets('shows a total below zero with a minus sign', (tester) async {
    await _pump(tester, const PointsExamScoring(incorrectPoints: -2));

    expect(find.text('−1 de 3 puntos', findRichText: true), findsOneWidget);
    expect(find.text('0% · Tiempo empleado: 02:05'), findsOneWidget);
  });
}
