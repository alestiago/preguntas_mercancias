import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

/// The widths of the colored segments, in order.
List<double> segmentWidths(WidgetTester tester, List<Color> colors) {
  return [
    for (final color in colors)
      tester
          .getSize(
            find.byWidgetPredicate(
              (widget) => widget is Container && widget.color == color,
            ),
          )
          .width,
  ];
}

Widget sized(Widget child) => Center(child: SizedBox(width: 300, child: child));

void main() {
  testWidgets('splits the width by value', (tester) async {
    await tester.pumpUiKit(
      sized(
        const AppProgressBar(
          segments: [
            AppProgressSegment(value: 1, color: Colors.green),
            AppProgressSegment(value: 1, color: Colors.orange),
          ],
          total: 4,
        ),
      ),
    );

    final [green, orange] = segmentWidths(tester, [
      Colors.green,
      Colors.orange,
    ]);
    expect(green, orange);
    // Two gaps (between the segments, and before the track) of 2 each.
    expect(green, closeTo((300 - 4) / 4, 0.01));
  });

  testWidgets('a tiny segment stays visible', (tester) async {
    await tester.pumpUiKit(
      sized(
        const AppProgressBar(
          segments: [AppProgressSegment(value: 1, color: Colors.green)],
          total: 4475,
        ),
      ),
    );

    expect(segmentWidths(tester, [Colors.green]).single, 4);
  });

  testWidgets('a segment of zero is not drawn', (tester) async {
    await tester.pumpUiKit(
      sized(
        const AppProgressBar(
          segments: [
            AppProgressSegment(value: 0, color: Colors.green),
            AppProgressSegment(value: 3, color: Colors.orange),
          ],
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Container && widget.color == Colors.green,
      ),
      findsNothing,
    );
  });

  testWidgets('fits many minimum widths in a small bar', (tester) async {
    await tester.pumpUiKit(
      Center(
        child: SizedBox(
          width: 20,
          child: AppProgressBar(
            segments: [
              for (var i = 0; i < 6; i++)
                const AppProgressSegment(value: 1, color: Colors.green),
            ],
            total: 10000,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('reads its semantic label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      sized(
        const AppProgressBar(
          segments: [AppProgressSegment(value: 248, color: Colors.green)],
          total: 540,
          semanticLabel: '248 de 540',
        ),
      ),
    );

    expect(find.bySemanticsLabel('248 de 540'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      sized(
        const AppProgressBar(
          segments: [AppProgressSegment(value: 1, color: Colors.green)],
          total: 2,
          style: AppProgressBarStyle(height: 12),
        ),
      ),
    );

    expect(tester.getSize(find.byType(AppProgressBar)).height, 12);
    final track = tester.widget<Container>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container && widget.color == testTheme.colors.track,
      ),
    );
    expect(track.color, testTheme.colors.track);
  });
}
