import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group(cacheSuccessfulFuture, () {
    test('shares a running load and reuses its result', () async {
      final source = Completer<Object>();
      var loadCount = 0;
      final load = cacheSuccessfulFuture(() {
        loadCount += 1;
        return source.future;
      });

      final first = load();
      final concurrent = load();

      expect(loadCount, 1);
      expect(identical(first, concurrent), isTrue);

      final value = Object();
      source.complete(value);

      expect(await first, same(value));
      expect(await load(), same(value));
      expect(loadCount, 1);
    });

    test('forgets a failed load so a later call can retry', () async {
      var loadCount = 0;
      final value = Object();
      final load = cacheSuccessfulFuture(() async {
        loadCount += 1;
        if (loadCount == 1) {
          throw StateError('First load failed.');
        }
        return value;
      });

      await expectLater(load(), throwsStateError);

      expect(await load(), same(value));
      expect(loadCount, 2);
    });

    test('catches a load that throws synchronously', () async {
      var loadCount = 0;
      final load = cacheSuccessfulFuture<int>(() {
        loadCount += 1;
        if (loadCount == 1) {
          throw StateError('Threw before returning a future.');
        }
        return Future.value(1);
      });

      await expectLater(load(), throwsStateError);
      expect(await load(), 1);
    });
  });
}
