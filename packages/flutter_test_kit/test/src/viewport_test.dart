import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

void main() {
  testWidgets('applies the size and text scale of a viewport', (tester) async {
    tester.useViewport(TestViewport.largeText);
    late MediaQueryData data;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          data = MediaQuery.of(context);
          return const SizedBox();
        },
      ),
    );

    expect(data.size, const Size(360, 800));
    expect(data.textScaler.scale(10), 20);
  });

  test('names viewports for file names', () {
    expect(
      TestViewport.all.map((viewport) => viewport.name),
      everyElement(matches(RegExp(r'^[a-z_]+$'))),
    );
  });
}
