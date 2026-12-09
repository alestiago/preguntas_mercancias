import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/history/widgets/exam_history_list.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

ExamResultRecord _result(ExamScoring scoring) {
  return ExamResultRecord(
    id: 1,
    examId: QuizAppFixtures.exam.id,
    settings: ExamResultSettings(
      presetName: 'Repaso',
      questionCount: 4,
      feedback: const EndOfExamFeedback(),
      scoring: scoring,
    ),
    startedAt: DateTime(2026, 12, 9, 18),
    finishedAt: DateTime(2026, 12, 9, 18, 30),
    elapsedTime: const Duration(minutes: 30),
    correctCount: 2,
    incorrectCount: 1,
    unansweredCount: 1,
    scoreRatio: scoring.scoreRatio(
      correctCount: 2,
      incorrectCount: 1,
      unansweredCount: 1,
    ),
  );
}

Future<void> _pump(WidgetTester tester, ExamResultRecord result) {
  return tester.pumpLocalizedPage(
    Scaffold(
      body: ExamHistoryTile(result: result, onTap: () {}),
    ),
  );
}

void main() {
  testWidgets('counts correct answers with the usual scoring', (tester) async {
    await _pump(tester, _result(const PointsExamScoring()));

    expect(find.text('2/4'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);
    expect(find.textContaining('Repaso · 30:00'), findsOneWidget);
  });

  testWidgets('gives points and the rules of a preset that penalizes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _result(const PointsExamScoring(incorrectPoints: -1)));

    expect(find.text('1/4'), findsOneWidget);
    expect(find.text('25 %'), findsOneWidget);
    expect(find.textContaining('Repaso · fallo −1 · 30:00'), findsOneWidget);
    // The row reads as one, with the score in points.
    expect(
      find.bySemanticsLabel(RegExp(r'1 de 4 puntos \(25%\)')),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
