import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/glossary/widgets/glossary_term_sheet.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_questions/quiz_questions.dart';

final _glossary = Glossary([
  GlossaryTerm(
    id: 'upp',
    term: 'Úlcera por presión',
    aliases: ['UPP'],
    definition: 'Lesión de la piel por una presión mantenida.',
  ),
  GlossaryTerm(
    id: 'epoc',
    term: 'EPOC',
    aliases: ['enfermedad pulmonar obstructiva crónica'],
    definition: 'Enfermedad del pulmón. Su factor de riesgo es el tabaco.',
  ),
]);

void main() {
  Future<QuizAppRobot> openGlossary(
    WidgetTester tester, {
    Glossary? glossary,
  }) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      loadGlossary: () async => glossary ?? _glossary,
      questionProgressStore: FakeQuestionProgressStore.closedAfterTest(),
    );
    final robot = QuizAppRobot(tester);
    await robot.openSettings();
    return robot;
  }

  testWidgets('settings has a Glosario section that counts the terms', (
    tester,
  ) async {
    await openGlossary(tester);

    expect(find.text('Glosario'), findsOneWidget);
    expect(find.text('Términos'), findsOneWidget);
    expect(find.text('2 términos con su definición'), findsOneWidget);
  });

  testWidgets('settings has no Glosario section without a glossary', (
    tester,
  ) async {
    await openGlossary(tester, glossary: Glossary.empty);

    expect(find.byKey(const ValueKey('glossary-section')), findsNothing);
  });

  testWidgets('lists every term under its letter, A–Z', (tester) async {
    final robot = await openGlossary(tester);

    await robot.openGlossary();

    expect(find.byKey(const ValueKey('glossary-letter-E')), findsOneWidget);
    expect(find.byKey(const ValueKey('glossary-letter-U')), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('EPOC')).dy,
      lessThan(tester.getTopLeft(find.text('Úlcera por presión')).dy),
    );
  });

  testWidgets('a term opens its definition', (tester) async {
    final robot = await openGlossary(tester);
    await robot.openGlossary();

    await tester.tap(find.byKey(const ValueKey('glossary-term-epoc')));
    await tester.pumpAndSettle();

    expect(find.byType(GlossaryTermSheet), findsOneWidget);
  });

  testWidgets('searching finds a term by an alias, and says which', (
    tester,
  ) async {
    final robot = await openGlossary(tester);
    await robot.openGlossary();

    await robot.searchGlossary('pulmonar');

    expect(
      find.byKey(const ValueKey('glossary-search-result-epoc')),
      findsOneWidget,
    );
    expect(
      find.text(
        'También: enfermedad pulmonar obstructiva crónica',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('glossary-term-upp')), findsNothing);
  });

  testWidgets('says when no term matches', (tester) async {
    final robot = await openGlossary(tester);
    await robot.openGlossary();

    await robot.searchGlossary('tiroides');

    expect(find.text('Ningún término contiene «tiroides».'), findsOneWidget);
  });

  testWidgets('clearing the search lists every term again', (tester) async {
    final robot = await openGlossary(tester);
    await robot.openGlossary();
    await robot.searchGlossary('tabaco');

    await tester.tap(
      find.byKey(const ValueKey('glossary-search-clear-button')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('glossary-alphabet')), findsOneWidget);
    expect(find.byKey(const ValueKey('glossary-term-upp')), findsOneWidget);
  });
}
