import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

void main() {
  const fieldKey = ValueKey('field');
  const resultsKey = ValueKey('results');
  final fieldFinder = find.byKey(fieldKey);
  final resultsFinder = find.byKey(resultsKey);

  AppSearchLayout layout({
    AppSearchLocation location = AppSearchLocation.adaptive,
    bool isSearching = false,
    AppSearchLayoutStyle? style,
  }) {
    return AppSearchLayout(
      location: location,
      isSearching: isSearching,
      style: style,
      field: const AppTextField(
        key: fieldKey,
        semanticLabel: 'Buscar',
        hint: Text('Buscar'),
      ),
      child: ListView(
        key: resultsKey,
        children: const [Text('Resultado 1'), Text('Resultado 2')],
      ),
    );
  }

  void setScreen(WidgetTester tester, Size size, {double bottomPadding = 0}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(bottom: bottomPadding);
    addTearDown(tester.view.reset);
  }

  group('adaptive', () {
    testWidgets('puts the field below the results on a phone', (tester) async {
      setScreen(tester, const Size(390, 844));
      await tester.pumpUiKit(layout());

      expect(
        tester.getTopLeft(fieldFinder).dy,
        greaterThan(tester.getBottomLeft(resultsFinder).dy),
      );
      expect(tester.getBottomLeft(fieldFinder).dy, lessThan(844));
    });

    testWidgets('keeps the field below the results on a phone held sideways', (
      tester,
    ) async {
      setScreen(tester, const Size(844, 390));
      await tester.pumpUiKit(layout());

      expect(
        tester.getTopLeft(fieldFinder).dy,
        greaterThan(tester.getBottomLeft(resultsFinder).dy),
      );
    });

    testWidgets('puts the field above the results on a wide screen', (
      tester,
    ) async {
      setScreen(tester, const Size(1200, 800));
      await tester.pumpUiKit(layout());

      expect(
        tester.getBottomLeft(fieldFinder).dy,
        lessThan(tester.getTopLeft(resultsFinder).dy),
      );
      // Inside the content width, like the rest of the screen.
      expect(
        tester.getSize(fieldFinder).width,
        AppLayout.maxContentWidth - 2 * AppLayout.pageHorizontalInset,
      );
    });
  });

  testWidgets('a fixed location wins over the screen size', (tester) async {
    setScreen(tester, const Size(390, 844));
    await tester.pumpUiKit(layout(location: AppSearchLocation.top));

    expect(
      tester.getBottomLeft(fieldFinder).dy,
      lessThan(tester.getTopLeft(resultsFinder).dy),
    );
  });

  testWidgets('keeps the field at the bottom clear of the gesture area', (
    tester,
  ) async {
    setScreen(tester, const Size(390, 844), bottomPadding: 34);
    await tester.pumpWidget(
      UiKitApp(
        theme: testTheme,
        home: Scaffold(body: layout(location: AppSearchLocation.bottom)),
      ),
    );

    expect(tester.getBottomLeft(fieldFinder).dy, 844 - 34 - AppSpacing.space8);
    // The results end at the bar, so they need no padding of their own.
    final results = tester.widget<ListView>(resultsFinder);
    expect(MediaQuery.paddingOf(tester.element(resultsFinder)).bottom, 0);
    expect(results.padding, isNull);
  });

  testWidgets('a screen reader reaches the field at the bottom first', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    setScreen(tester, const Size(390, 844));
    await tester.pumpUiKit(layout(location: AppSearchLocation.bottom));

    final traversal = tester.semantics.simulatedAccessibilityTraversal();
    final labels = [for (final node in traversal) node.label];
    final field = labels.indexWhere((label) => label.contains('Buscar'));
    final result = labels.indexOf('Resultado 1');
    expect(field, isNot(-1));
    expect(field, lessThan(result));
    semantics.dispose();
  });

  testWidgets('shows the progress bar only while searching', (tester) async {
    setScreen(tester, const Size(390, 844));
    await tester.pumpUiKit(layout());
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.pumpUiKit(layout(isSearching: true));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    // The previous results stay.
    expect(find.text('Resultado 1'), findsOneWidget);
  });

  testWidgets('applies its style', (tester) async {
    setScreen(tester, const Size(390, 844));
    const background = Color(0xFF112233);
    const progress = Color(0xFF445566);
    await tester.pumpUiKit(
      layout(
        isSearching: true,
        style: const AppSearchLayoutStyle(
          barBackgroundColor: background,
          barPadding: EdgeInsets.all(30),
          progressColor: progress,
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == background,
      ),
      findsOneWidget,
    );
    expect(tester.getSize(fieldFinder).width, 390 - 60);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .color,
      progress,
    );
  });

  testWidgets('takes its style from the theme', (tester) async {
    setScreen(tester, const Size(390, 844));
    await tester.pumpUiKit(
      layout(),
      theme: UiKitThemeData(
        colors: testTheme.colors,
        searchLayoutStyle: const AppSearchLayoutStyle(
          barPadding: EdgeInsets.all(40),
        ),
      ),
    );

    expect(tester.getSize(fieldFinder).width, 390 - 80);
  });
}
