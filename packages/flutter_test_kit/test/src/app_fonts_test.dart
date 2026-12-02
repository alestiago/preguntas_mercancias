import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('real fonts give text real widths', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('iiii', style: TextStyle(fontFamily: 'Roboto')),
              Text('MMMM', style: TextStyle(fontFamily: 'Roboto')),
            ],
          ),
        ),
      ),
    );

    // The test font draws every glyph as the same square.
    expect(
      tester.getSize(find.text('iiii')).width,
      lessThan(tester.getSize(find.text('MMMM')).width),
    );
  });
}
