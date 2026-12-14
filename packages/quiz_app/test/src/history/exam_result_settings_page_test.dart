import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:quiz_app/src/history/exam_result_settings_page.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

final _finishedAt = DateTime(2026, 12, 9, 18, 40);

Future<void> _pump(
  WidgetTester tester,
  ExamResultSettings settings, {
  bool hasGlossary = false,
}) {
  return tester.pumpLocalizedPage(
    ExamResultSettingsPage(
      settings: settings,
      finishedAt: _finishedAt,
      hasGlossary: hasGlossary,
    ),
  );
}

Finder _within(Key key, String text) =>
    find.descendant(of: find.byKey(key), matching: find.text(text));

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
      _within(ExamResultSettingsPage.nameKey, 'Con penalización'),
      findsOneWidget,
    );
    expect(
      _within(ExamResultSettingsPage.questionCountKey, '40 preguntas'),
      findsOneWidget,
    );
    expect(
      _within(ExamResultSettingsPage.drawKey, 'Las que fallaste'),
      findsOneWidget,
    );
    expect(
      _within(ExamResultSettingsPage.feedbackKey, 'Al final'),
      findsOneWidget,
    );
    for (final part in ['+1 (Acierto),', '−0,25 (Fallo),', '+0 (En blanco)']) {
      expect(_within(ExamResultSettingsPage.scoringKey, part), findsOneWidget);
    }

    final order = [
      'Nombre',
      'Cuántas',
      'Cuáles salen',
      'Ves si aciertas',
      'Puntuación',
    ].map((label) => tester.getTopLeft(find.text(label)).dy).toList();
    expect(order, [...order]..sort());
  });

  testWidgets('says the settings are the copy kept with the result', (
    tester,
  ) async {
    await _pump(tester, preset);

    final note = find.text(
      'Así estaba la plantilla cuando hiciste este simulacro, el 9 de '
      'diciembre de 2026 a las 18:40. Si la cambias, esto no cambia.',
    );
    expect(note, findsOneWidget);
    expect(
      tester.getTopLeft(note).dy,
      greaterThan(tester.getTopLeft(find.text('Puntuación')).dy),
      reason: 'The note comes after the settings.',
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
      _within(ExamResultSettingsPage.nameKey, 'Examen oficial'),
      findsOneWidget,
    );
    expect(find.textContaining('Así era el examen oficial'), findsOneWidget);
    expect(
      _within(ExamResultSettingsPage.drawKey, 'De todo el temario'),
      findsOneWidget,
    );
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
      _within(ExamResultSettingsPage.feedbackKey, 'En cada pregunta'),
      findsOneWidget,
    );
    expect(
      find.text('Solo entre las preguntas de tu búsqueda «tacógrafo».'),
      findsOneWidget,
    );
  });

  group('definitions of terms', () {
    testWidgets('say the official exam hid them, in the order of the editor', (
      tester,
    ) async {
      await _pump(
        tester,
        ExamResultSettings.officialExam(
          const ExamSpecification(id: 'exam', questionCount: 30),
        ),
        hasGlossary: true,
      );

      expect(
        _within(ExamResultSettingsPage.termDefinitionsKey, 'Sin definiciones'),
        findsOneWidget,
      );
      final order = [
        'Ves si aciertas',
        'Puntuación',
        'Definiciones de términos',
      ].map((label) => tester.getTopLeft(find.text(label)).dy).toList();
      expect(order, [...order]..sort());
    });

    testWidgets('say a preset showed them', (tester) async {
      await _pump(tester, preset, hasGlossary: true);

      expect(
        _within(ExamResultSettingsPage.termDefinitionsKey, 'Con definiciones'),
        findsOneWidget,
      );
    });

    testWidgets('are not mentioned in a bank without terms', (tester) async {
      await _pump(tester, preset);

      expect(
        find.byKey(ExamResultSettingsPage.termDefinitionsKey),
        findsNothing,
      );
    });
  });
}
