import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/practice/session/question_answer_presentation.dart';
import 'package:quiz_app/src/practice/widgets/answer_feedback.dart';
import 'package:quiz_questions/quiz_questions.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  group(AnswerVerdictBanner, () {
    Future<void> pumpVerdict(
      WidgetTester tester, {
      required QuestionOption selectedOption,
      QuestionAnswerPresentation? answerPresentation,
    }) {
      final question = QuizAppFixtures.longQuestion();
      return tester.pumpLocalizedPage(
        Scaffold(
          body: AnswerVerdictBanner(
            question: question,
            answerPresentation:
                answerPresentation ??
                QuestionAnswerPresentation.inSourceOrder(question),
            selectedOption: selectedOption,
          ),
        ),
      );
    }

    testWidgets('says that a correct answer is correct', (tester) async {
      await pumpVerdict(tester, selectedOption: QuestionOption.a);

      expect(find.text('Correcta'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('names the correct option by its displayed label', (
      tester,
    ) async {
      final question = QuizAppFixtures.longQuestion();
      // Smart shuffling never leaves the correct answer, A, where it was.
      final presentation = QuestionAnswerPresentation.forSession(
        question,
        shuffleAnswers: true,
        random: Random(1),
      );
      final displayedCode = presentation
          .displayOptionFor(question.correctOption)
          .code;
      expect(displayedCode, isNot('A'));

      await pumpVerdict(
        tester,
        selectedOption: QuestionOption.b,
        answerPresentation: presentation,
      );

      expect(find.text('Incorrecta · Era la $displayedCode'), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsOneWidget);
    });

    testWidgets('reads the correct answer and its rule to screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.useViewport(
        const TestViewport('narrow_large_text', Size(320, 760), textScale: 2),
      );

      await pumpVerdict(tester, selectedOption: QuestionOption.b);

      expect(
        find.bySemanticsLabel(
          'Incorrecta. Respuesta correcta: A. Respuesta A con suficiente '
          'texto para ocupar varias lineas.. Norma: Norma larga',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });

  testWidgets('AnswerReferenceNote shows the rule', (tester) async {
    await tester.pumpLocalizedPage(
      const Scaffold(body: AnswerReferenceNote(reference: 'Norma larga')),
    );

    expect(find.text('Norma: Norma larga'), findsOneWidget);
  });
}
