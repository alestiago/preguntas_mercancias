import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/practice/summary/practice_summary.dart';
import 'package:quiz_app/src/practice/summary/widgets/practice_summary_question_tile.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

final _question = QuizAppFixtures.questions().first;

final _correct = PracticeSummaryQuestion.of(
  _question,
  selectedOption: _question.correctOption,
);
final _incorrect = PracticeSummaryQuestion.of(
  _question,
  selectedOption: QuizAppFixtures.wrongOptionFor(_question),
);
final _unanswered = PracticeSummaryQuestion.of(_question, selectedOption: null);

const _penalty = PointsExamScoring(incorrectPoints: -0.25);

Future<void> _pump(
  WidgetTester tester,
  PracticeSummaryQuestion question, {
  ExamScoring? scoring,
}) {
  return tester.pumpLocalizedPage(
    Scaffold(
      body: PracticeSummaryQuestionTile(question: question, scoring: scoring),
    ),
  );
}

void main() {
  testWidgets('shows the right answer of a question missed', (tester) async {
    await _pump(tester, _incorrect);

    expect(find.text('Primera pregunta'), findsOneWidget);
    expect(
      find.textContaining('Correcta: ${_question.correctAnswer.text}'),
      findsOneWidget,
    );
  });

  testWidgets('says when a question was left unanswered', (tester) async {
    await _pump(tester, _unanswered);

    expect(find.textContaining('1A01001 · Sin responder'), findsOneWidget);
  });

  testWidgets('shows no points without a scoring', (tester) async {
    await _pump(tester, _incorrect);

    expect(find.text('−0,25'), findsNothing);
  });

  testWidgets('shows what a question added or took away', (tester) async {
    await _pump(tester, _correct, scoring: _penalty);
    final added = tester.widget<Text>(find.text('+1'));
    expect(added.style?.color, QuizAppFixtures.theme.colors.onCorrectContainer);

    await _pump(tester, _incorrect, scoring: _penalty);
    final takenAway = tester.widget<Text>(find.text('−0,25'));
    expect(
      takenAway.style?.color,
      QuizAppFixtures.theme.colors.onIncorrectContainer,
    );
  });

  testWidgets('leaves out points that change nothing', (tester) async {
    await _pump(tester, _unanswered, scoring: _penalty);

    expect(find.text('0'), findsNothing);
  });
}
