import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

const _bank = QuestionBankManifest(
  id: 'small',
  packageName: 'small',
  edition: 'small',
  sections: [QuestionSection(code: 'ENF', title: 'Enfermería')],
  exams: [ExamSpecification(id: 'short', questionCount: 2)],
);

/// A bank unlike mercancías: one section, no references, a short exam.
void main() {
  Future<void> pumpSmallBank(WidgetTester tester) async {
    final progressStore = FakeQuestionProgressStore.closedAfterTest();
    await tester.pumpApp(
      configuration: buildTestConfiguration(
        questionBank: _bank,
        questionCredits: 'Fuente de prueba',
      ),
      questionProgressStore: progressStore,
      loadQuestions: (_) async => [
        for (var number = 1; number <= 3; number += 1)
          Question(
            code: 'ENF23-00$number',
            section: 'ENF',
            prompt: 'Pregunta $number',
            answers: [
              for (final option in QuestionOption.values)
                QuestionAnswer(option: option, text: 'Texto ${option.code}'),
            ],
            correctOption: QuestionOption.a,
          ),
      ],
    );
  }

  testWidgets('shows its title', (tester) async {
    await pumpSmallBank(tester);

    expect(find.text('Preguntas de prueba'), findsOneWidget);
  });

  testWidgets('its exam has the number of questions of the bank', (
    tester,
  ) async {
    await pumpSmallBank(tester);

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-simulacro-count')))
          .data,
      '2',
    );
    await tester.tap(find.byKey(const ValueKey('start-simulacro-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pregunta 1 de 2'), findsOneWidget);
  });

  testWidgets('practice hides the only section and missing references', (
    tester,
  ) async {
    await pumpSmallBank(tester);
    await tester.tap(find.byKey(const ValueKey('home-unanswered-stat')));
    await tester.pumpAndSettle();

    expect(find.byType(ChoiceChip), findsNothing);

    final answer = find.byKey(const ValueKey('answer-A'));
    await tester.ensureVisible(answer);
    await tester.tap(answer);
    await tester.pumpAndSettle();

    expect(find.text('Correcta'), findsOneWidget);
    expect(find.textContaining('Norma'), findsNothing);
  });

  testWidgets('settings cite the source of the questions', (tester) async {
    await pumpSmallBank(tester);
    final robot = QuizAppRobot(tester);
    await robot.openSettings();

    expect(find.text('Fuente de las preguntas'), findsOneWidget);
    expect(find.text('Fuente de prueba'), findsNothing);

    await robot.openQuestionCredits();

    expect(find.text('Fuente de prueba'), findsOneWidget);
  });
}
