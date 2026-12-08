import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../src/widgetbook_app.dart';

/// Sheets and dialogs open as routes above the use case, outside what the
/// addons wrap, so they rely on the app builder for the theme.
void main() {
  Future<void> openUseCase(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(QuizWidgetbookApp(initialRoute: '/?path=$path'));
    await tester.pump();
  }

  testWidgets('a sheet opened from a story gets the theme', (tester) async {
    await openUseCase(tester, 'ui_kit/lib/src/sheet/appsheet/shown');

    await tester.tap(find.text('Abrir la hoja'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppSheet), findsOneWidget);
  });

  testWidgets('a definition opened from annotated text gets the theme', (
    tester,
  ) async {
    await openUseCase(
      tester,
      'ui_kit/lib/src/annotated_text/appannotatedtext/default',
    );

    await tester.tapOnText(find.textRange.ofSubstring('RCP'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppSheet), findsOneWidget);
  });
}
