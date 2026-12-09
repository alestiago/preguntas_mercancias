import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_analytics/quiz_analytics.dart' show AnalyticsScreen;
import 'package:quiz_app/src/history/exam_result_settings_page.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

final _finishedAt = DateTime(2026, 12, 9, 18, 40);

Future<void> _pump(WidgetTester tester, ExamResultSettings settings) {
  return tester.pumpLocalizedPage(
    ExamResultSettingsPage(settings: settings, finishedAt: _finishedAt),
  );
}

Finder _within(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

void main() {
  const preset = ExamResultSettings(
    presetName: 'Con penalización',
    questionCount: 40,
    feedback: EndOfExamFeedback(),
    scoring: PointsExamScoring(incorrectPoints: -0.25),
    draw: MistakesFirstExamDraw(),
  );

  test('is its own analytics screen', () {
    expect(
      ExamResultSettingsPage(settings: preset, finishedAt: _finishedAt).screen,
      AnalyticsScreen.examResultSettings,
    );
  });

  testWidgets('shows every setting of a preset in the order of the editor', (
    tester,
  ) async {
    await _pump(tester, preset);

    expect(find.text('Ajustes del simulacro'), findsOneWidget);
    expect(
      _within('exam-result-settings-name', 'Con penalización'),
      findsOneWidget,
    );
    expect(
      _within('exam-result-settings-question-count', '40'),
      findsOneWidget,
    );
    expect(
      _within('exam-result-settings-feedback', 'Al final'),
      findsOneWidget,
    );
    expect(_within('exam-result-settings-draw', 'Fallos'), findsOneWidget);
    expect(
      _within('exam-result-settings-correct-points', '+1'),
      findsOneWidget,
    );
    expect(
      _within('exam-result-settings-incorrect-points', '−0,25'),
      findsOneWidget,
    );
    expect(
      _within('exam-result-settings-unanswered-points', '0'),
      findsOneWidget,
    );

    final order = [
      'Nombre',
      'Número de preguntas',
      'Corrección',
      'Qué preguntas salen',
      'Puntuación',
    ].map((label) => tester.getTopLeft(find.text(label)).dy).toList();
    expect(order, [...order]..sort());
  });

  testWidgets('says the settings are the copy kept with the result', (
    tester,
  ) async {
    await _pump(tester, preset);

    expect(
      find.text(
        'Así estaba la plantilla cuando hiciste este simulacro, el 9 de '
        'diciembre de 2026 a las 18:40. Si la cambias, esto no cambia.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('names the official exam when there was no preset', (
    tester,
  ) async {
    await _pump(
      tester,
      ExamResultSettings.officialExam(
        const ExamSpecification(id: 'exam', questionCount: 30),
      ),
    );

    expect(
      _within('exam-result-settings-name', 'Examen oficial'),
      findsOneWidget,
    );
    expect(find.textContaining('Así era el examen oficial'), findsOneWidget);
    expect(_within('exam-result-settings-draw', 'Todas'), findsOneWidget);
  });

  testWidgets('says the questions came from a search', (tester) async {
    await _pump(
      tester,
      const ExamResultSettings(
        questionCount: 10,
        feedback: ImmediateExamFeedback(),
        searchText: 'tacógrafo',
      ),
    );

    expect(
      _within('exam-result-settings-feedback', 'En cada pregunta'),
      findsOneWidget,
    );
    expect(
      find.text('Solo entre las preguntas de tu búsqueda «tacógrafo».'),
      findsOneWidget,
    );
  });

  testWidgets('colors points that add green and points that take away red', (
    tester,
  ) async {
    await _pump(tester, preset);

    final added = tester.widget<Text>(
      _within('exam-result-settings-correct-points', '+1'),
    );
    final takenAway = tester.widget<Text>(
      _within('exam-result-settings-incorrect-points', '−0,25'),
    );
    expect(added.style?.color, QuizAppFixtures.theme.colors.onCorrectContainer);
    expect(
      takenAway.style?.color,
      QuizAppFixtures.theme.colors.onIncorrectContainer,
    );
  });
}
