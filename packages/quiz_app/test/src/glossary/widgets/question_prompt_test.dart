import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/glossary/widgets/glossary_term_sheet.dart';
import 'package:quiz_app/src/glossary/widgets/question_prompt.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final question = QuizAppFixtures.questionWithGlossaryTerm();

  List<AppTextAnnotation> annotationsOf(WidgetTester tester) => tester
      .widget<AppAnnotatedText>(find.byType(AppAnnotatedText))
      .annotations;

  testWidgets('links the terms the glossary knows', (tester) async {
    await tester.pumpLocalizedPage(
      Scaffold(
        body: QuestionPrompt(
          question: question,
          glossary: QuizAppFixtures.glossary(),
        ),
      ),
    );

    final annotation = annotationsOf(tester).single;
    expect(annotation.range.textInside(question.prompt), 'EPOC');
    expect(annotation.semanticLabel, 'EPOC, ver definición');
    expect(annotation.selected, isFalse);
  });

  testWidgets('opens the definition, and marks the term while it shows', (
    tester,
  ) async {
    await tester.pumpLocalizedPage(
      Scaffold(
        body: QuestionPrompt(
          question: question,
          glossary: QuizAppFixtures.glossary(),
        ),
      ),
    );

    await tester.tapOnText(find.textRange.ofSubstring('EPOC'));
    await tester.pumpAndSettle();

    expect(find.byType(GlossaryTermSheet), findsOneWidget);
    expect(
      find.text('Enfermedad pulmonar obstructiva crónica.'),
      findsOneWidget,
    );
    expect(annotationsOf(tester).single.selected, isTrue);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.byType(GlossaryTermSheet), findsNothing);
    expect(annotationsOf(tester).single.selected, isFalse);
  });

  testWidgets('shows the prompt as plain text without a glossary', (
    tester,
  ) async {
    await tester.pumpLocalizedPage(
      Scaffold(body: QuestionPrompt(question: question)),
    );

    expect(find.text(question.prompt, findRichText: true), findsOneWidget);
    expect(annotationsOf(tester), isEmpty);
  });

  testWidgets('skips terms the glossary does not know', (tester) async {
    await tester.pumpLocalizedPage(
      Scaffold(
        body: QuestionPrompt(
          question: question,
          glossary: Glossary([
            GlossaryTerm(id: 'vih', term: 'VIH', definition: 'Virus.'),
          ]),
        ),
      ),
    );

    expect(annotationsOf(tester), isEmpty);
  });

  testWidgets('in the app, a practice question opens its terms', (
    tester,
  ) async {
    await tester.pumpApp(
      loadQuestions: (_) async => [question],
      loadGlossary: () async => QuizAppFixtures.glossary(),
      questionProgressStore: FakeQuestionProgressStore.closedAfterTest(),
    );
    final robot = QuizAppRobot(tester);

    await robot.openPendingPractice(section: '1A');
    await robot.openGlossaryTerm('EPOC');

    expect(
      find.text('Enfermedad pulmonar obstructiva crónica.'),
      findsOneWidget,
    );
  });
}
