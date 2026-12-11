import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
    expect(find.text(barHint), findsOneWidget);
    expect(find.text(fieldHint), findsOneWidget);
    expect(field.hitTestable(), findsNothing);

    await tester.pumpAndSettle();
    final fieldRect = tester.getRect(field);
    expect(fieldRect.top, lessThan(barRect.top));
    expect(find.text(barHint), findsNothing);
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);

    await tester.enterText(field, 'segunda');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Closing, the drawing of the field keeps what was typed.
    expect(find.text('segunda'), findsOneWidget);
    expect(find.text(barHint), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.getRect(bar), barRect);
    expect(field, findsNothing);
  });
}
