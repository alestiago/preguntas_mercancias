import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.homeQuestions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      questionSearch: FakeQuestionSearch.closedAfterTest(),
    );
  }

  final bar = find.byKey(HomeProgressSummary.searchButtonKey);
  final field = find.byKey(QuestionSearchView.searchFieldKey);
  const barHint = 'Buscar preguntas';
  const fieldHint = 'Palabras, norma o código';

  /// The bar's hint drawn anywhere but in the search's title, which says the
  /// same.
  int barHints() {
    final title = find.descendant(
      of: find.byType(AppTopBar),
      matching: find.text(barHint),
    );
    return find.text(barHint).evaluate().length - title.evaluate().length;
  }

  testWidgets('home bar looks like the search field it opens', (tester) async {
    await pumpHome(tester);
    final barSize = tester.getSize(bar);
    final barColor = tester.widget<Material>(
      find.descendant(of: bar, matching: find.byType(Material)).first,
    );

    await QuizAppRobot(tester).openSearch();
    final fieldDecorator = tester.widget<InputDecorator>(
      find.descendant(of: field, matching: find.byType(InputDecorator)),
    );

    expect(tester.getSize(field).height, barSize.height);
    expect(barColor.color, fieldDecorator.decoration.fillColor);
  });

  testWidgets('flies from the bar to the field and back', (tester) async {
    await pumpHome(tester);
    final barRect = tester.getRect(bar);

    await tester.tap(bar);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // In flight, a drawing of both ends crossfades; the text field itself
    // waits, unseen, where the flight lands.
    expect(barHints(), 1);
    expect(find.text(fieldHint), findsOneWidget);
    expect(field.hitTestable(), findsNothing);

    await tester.pumpAndSettle();
    final fieldRect = tester.getRect(field);
    expect(fieldRect.top, lessThan(barRect.top));
    expect(barHints(), 0);
    expect(tester.widget<AppTextField>(field).focusNode!.hasFocus, isTrue);

    await tester.enterText(field, 'segunda');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Closing, the drawing of the field keeps what was typed.
    expect(find.text('segunda'), findsOneWidget);
    expect(barHints(), 1);

    await tester.pumpAndSettle();
    expect(tester.getRect(bar), barRect);
    expect(field, findsNothing);
  });

  group('with the app fonts', () {
    // The test font hides the misalignment: an empty line of Inter with an
    // even leading has its baseline a pixel lower than a written one.
    setUpAll(loadAppFonts);

    testWidgets('centers the hint in the bar and in the field', (tester) async {
      await pumpHome(tester);
      final barHint = find.descendant(
        of: bar,
        matching: find.text('Buscar preguntas'),
      );
      expect(
        tester.getCenter(barHint).dy,
        moreOrLessEquals(tester.getCenter(bar).dy, epsilon: 0.01),
      );

      await QuizAppRobot(tester).openSearch();
      final fieldHintText = find.descendant(
        of: field,
        matching: find.text(fieldHint),
      );
      expect(
        tester.getCenter(fieldHintText).dy,
        moreOrLessEquals(tester.getCenter(field).dy, epsilon: 0.01),
      );
    });
  });
}
