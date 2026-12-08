import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import '../src/support/use_case_frame.dart';
import '../src/widgetbook_app.dart';
import '../src/widgetbook_directories.dart';

void main() {
  final uiKit = widgetbookDirectories.firstWhere(
    (node) => node.name == 'ui_kit',
  );

  void testStories(WidgetbookNode node, String parentPath) {
    final path = '$parentPath${node.name}';
    for (final child in node.children ?? const <WidgetbookNode>[]) {
      testStories(child, '$path/');
    }
    if (node is! WidgetbookUseCase) {
      return;
    }

    testWidgets('renders $path', (tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final route = path.replaceAll(' ', '-').toLowerCase();

      await tester.pumpWidget(QuizWidgetbookApp(initialRoute: '/?path=$route'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      // `UseCaseFrame` surrounds every story, so finding it means that the
      // route led to one.
      expect(find.byType(UseCaseFrame), findsOneWidget);
    });
  }

  testStories(uiKit, '');
}
