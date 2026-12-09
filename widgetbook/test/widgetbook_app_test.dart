import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import '../src/widgetbook_app.dart';
import '../src/widgetbook_directories.dart';

void main() {
  testWidgets('builds the Widgetbook application', (tester) async {
    await tester.pumpWidget(const QuizWidgetbookApp());
    await tester.pump();

    expect(find.byType(Widgetbook), findsOneWidget);
  });

  test('registers the mirrored package trees', () {
    expect(widgetbookDirectories.map((node) => node.name), [
      'ui_kit',
      'quiz_app',
      'pm_app',
      'scs_preguntas',
    ]);
    for (final package in widgetbookDirectories) {
      expect(package.children!.single.name, 'lib');
    }
  });
}
