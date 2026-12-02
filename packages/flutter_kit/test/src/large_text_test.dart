import 'package:flutter/widgets.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('prefersLargeText', () {
    Future<bool> prefersLargeTextAt(WidgetTester tester, double scale) async {
      late bool result;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Builder(
            builder: (context) {
              result = context.prefersLargeText;
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('is false at the default text scale', (tester) async {
      expect(await prefersLargeTextAt(tester, 1), isFalse);
    });

    testWidgets('is false at the threshold itself', (tester) async {
      expect(await prefersLargeTextAt(tester, largeTextScale), isFalse);
    });

    testWidgets('is true above the threshold', (tester) async {
      expect(await prefersLargeTextAt(tester, 2), isTrue);
    });
  });
}
