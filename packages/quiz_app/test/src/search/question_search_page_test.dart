import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:quiz_app/src/shared/widgets/highlighted_text_view.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  late FakeQuestionSearch search;

  setUp(() => search = FakeQuestionSearch.closedAfterTest());

  Future<QuizAppRobot> openSearch(WidgetTester tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.homeQuestions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      settingsRepository: FakeSettingsRepository.closedAfterTest(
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
      find.byKey(QuestionSearchResultTile.resultKey('1A01002')),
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
      find.byKey(QuestionSearchResultTile.resultKey('1A01001')),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '1B'));
    await tester.pumpAndSettle();

    expect(search.queries.last.sections, {'1B'});
    expect(find.text('Ninguna pregunta contiene «pregunta».'), findsOneWidget);
  });

  testWidgets('on a phone, the field sits under the results, focused', (
    tester,
  ) async {
    tester.useViewport(TestViewport.phone);
    final robot = await openSearch(tester);
    await robot.searchFor('segunda');

    final field = find.byKey(QuestionSearchView.searchFieldKey);
    final results = find.byKey(QuestionSearchView.resultsKey);
    expect(
      tester.getTopLeft(field).dy,
      greaterThan(tester.getBottomLeft(results).dy),
    );
    expect(tester.widget<AppTextField>(field).focusNode!.hasFocus, isTrue);
    expect(
      find.descendant(
        of: find.byType(AppTopBar),
        matching: find.text('Buscar preguntas'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a first search keeps the help under a progress bar', (
    tester,
  ) async {
    await openSearch(tester);
    const help =
        'Busca por palabras del enunciado o de las respuestas, '
        'por norma (por ejemplo, Ley 16/1987) o por código de pregunta.';

    await tester.enterText(
      find.byKey(QuestionSearchView.searchFieldKey),
      'segunda',
    );
    await tester.pump();

    expect(find.text(help), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(AppLoadingIndicator), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(help), findsNothing);
    expect(find.text('Segunda pregunta'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('a new search keeps the last results under a progress bar', (
    tester,
  ) async {
    final robot = await openSearch(tester);
    await robot.searchFor('segunda');

    await tester.enterText(
      find.byKey(QuestionSearchView.searchFieldKey),
      'segunda pregunta',
    );
    await tester.pump();

    expect(find.text('Segunda pregunta'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  group('the section chips sit between the field and the results', () {
    final field = find.byKey(QuestionSearchView.searchFieldKey);
    final chips = find.byKey(QuestionSearchView.sectionSelectorKey);
    final results = find.byKey(QuestionSearchView.resultsKey);

    testWidgets('above the field on a phone', (tester) async {
      tester.useViewport(TestViewport.phone);
      final robot = await openSearch(tester);
      await robot.searchFor('segunda');

      expect(
        tester.getTopLeft(chips).dy,
        greaterThan(tester.getBottomLeft(results).dy),
      );
      expect(
        tester.getBottomLeft(chips).dy,
        lessThan(tester.getTopLeft(field).dy),
      );
    });

    testWidgets('below the field on a wide screen', (tester) async {
      tester.useViewport(TestViewport.tablet);
      final robot = await openSearch(tester);
      await robot.searchFor('segunda');

      expect(
        tester.getTopLeft(chips).dy,
        greaterThan(tester.getBottomLeft(field).dy),
      );
      expect(
        tester.getBottomLeft(chips).dy,
        lessThan(tester.getTopLeft(results).dy),
      );
    });
  });

  testWidgets('clears the search', (tester) async {
    final robot = await openSearch(tester);
    await robot.searchFor('segunda');

    await tester.tap(find.byKey(QuestionSearchView.clearButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('segunda'), findsNothing);
    expect(find.text('Segunda pregunta'), findsNothing);
    final field = tester.widget<AppTextField>(
      find.byKey(QuestionSearchView.searchFieldKey),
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
    await robot.retry();
    await robot.searchFor('segunda');

    expect(find.text('Segunda pregunta'), findsOneWidget);
  });

  testWidgets('shows a failed search and retries it', (tester) async {
    final robot = await openSearch(tester);
    search.searchError = StateError('Search failed.');

    await robot.searchFor('segunda');
    expect(find.text('No se pudo completar la búsqueda.'), findsOneWidget);

    search.searchError = null;
    await robot.retry();

    expect(find.text('Segunda pregunta'), findsOneWidget);
  });
}
