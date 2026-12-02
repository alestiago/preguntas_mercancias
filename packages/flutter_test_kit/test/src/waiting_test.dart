import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

void main() {
  group(waitUntil, () {
    test('returns once the condition holds', () async {
      var ready = false;
      unawaited(Future<void>.delayed(Duration.zero, () => ready = true));

      await waitUntil(() => ready);

      expect(ready, isTrue);
    });

    test('fails the test when the condition never holds', () async {
      await expectLater(
        waitUntil(() => false, timeout: const Duration(milliseconds: 20)),
        throwsA(isA<TestFailure>()),
      );
    });
  });

  group(firstWithin, () {
    test('returns the first matching value', () async {
      final values = Stream.fromIterable([1, 2, 3, 4]);

      expect(await firstWithin(values, (value) => value.isEven), 2);
    });

    test('fails with the current value when nothing matches', () async {
      final controller = StreamController<int>();
      addTearDown(controller.close);

      await expectLater(
        firstWithin(
          controller.stream,
          (value) => value > 0,
          timeout: const Duration(milliseconds: 20),
          describeCurrent: () => 'state 0',
        ),
        throwsA(
          isA<TestFailure>().having(
            (failure) => failure.message,
            'message',
            contains('current: state 0'),
          ),
        ),
      );
    });
  });
}
