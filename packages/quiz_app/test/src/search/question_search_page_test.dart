import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_app/src/shared/widgets/highlighted_text_view.dart';

import 'package:quiz_app_test/quiz_app_test.dart';

void main() {
  late FakeQuestionSearch search;

  setUp(() => search = FakeQuestionSearch.closedAfterTest());

  Future<QuizAppRobot> openSearch(WidgetTester tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.homeQuestions(),
      questionProgressStore: FakeQuestionProgressStore.closedAfterTest(),
      settingsStore: FakeSettingsStore.closedAfterTest(
        answerShuffleEnabled: false,
        onboardingCompleted: true,
      ),
      questionSearch: search,
    );
    final robot = QuizAppRobot(tester);
    await robot.openSearch();
    return robot;
  }

  testWidgets('finds a question from home and opens it on its own', (
    tester,
  ) async {
    final robot = await openSearch(tester);

    expect(
      find.text(
        'Busca por palabras del enunciado o de las respuestas, '
        'por norma (por ejemplo, Ley 16/1987) o por código de pregunta.',
      ),
      findsOneWidget,
    );

    await robot.searchFor('segunda');

    expect(find.text('Segunda pregunta'), findsOneWidget);
    expect(find.text('1A01002'), findsOneWidget);
    expect(find.text('Primera pregunta'), findsNothing);

    await robot.openSearchResult('1A01002');

    expect(find.text('Segunda pregunta'), findsOneWidget);
    expect(find.text('Pregunta 1 de 1'), findsOneWidget);

    await robot.back();

    // The search is still there, with its text and results.
    expect(find.text('segunda'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('question-search-result-1A01002')),
      findsOneWidget,
    );
  });

  testWidgets('marks the matching words and shows a matching reference', (
    tester,
  ) async {
    final robot = await openSearch(tester);

    await robot.searchFor('norma terc');

    final highlighted = [
      for (final view in tester.widgetList<HighlightedTextView>(
        find.byType(HighlightedTextView),
      ))
        for (final segment in view.text.segments)
          if (segment.inRange) segment.text,
    ];
    expect(find.text('Norma tercera'), findsOneWidget);
    expect(highlighted, ['Tercera', 'Norma', 'tercera']);
  });

  testWidgets('says when nothing matched', (tester) async {
    final robot = await openSearch(tester);

    await robot.searchFor('inexistente');

    expect(
      find.text('Ninguna pregunta contiene «inexistente».'),
      findsOneWidget,
    );
  });

  testWidgets('searches only the chosen section', (tester) async {
    final robot = await openSearch(tester);
    await robot.searchFor('pregunta');
    expect(
      find.byKey(const ValueKey('question-search-result-1A01001')),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '1B'));
    await tester.pumpAndSettle();

    expect(search.queries.last.sections, {'1B'});
    expect(find.text('Ninguna pregunta contiene «pregunta».'), findsOneWidget);
  });

  testWidgets('clears the search', (tester) async {
    final robot = await openSearch(tester);
    await robot.searchFor('segunda');

    await tester.tap(
      find.byKey(const ValueKey('question-search-clear-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('segunda'), findsNothing);
    expect(find.text('Segunda pregunta'), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('question-search-field')),
    );
    expect(field.focusNode!.hasFocus, isTrue);
    expect(
      find.descendant(
        of: find.byType(AppMessagePanel),
        matching: find.byIcon(Icons.search),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows a failed preparation and retries it', (tester) async {
    search.indexError = StateError('Index failed.');
    final robot = await openSearch(tester);

    expect(find.text('No se pudo preparar la búsqueda.'), findsOneWidget);

    search.indexError = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    await robot.searchFor('segunda');

    expect(find.text('Segunda pregunta'), findsOneWidget);
  });

  testWidgets('shows a failed search and retries it', (tester) async {
    final robot = await openSearch(tester);
    search.searchError = StateError('Search failed.');

    await robot.searchFor('segunda');
    expect(find.text('No se pudo completar la búsqueda.'), findsOneWidget);

    search.searchError = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Segunda pregunta'), findsOneWidget);
  });
}
