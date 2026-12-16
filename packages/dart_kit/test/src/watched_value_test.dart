import 'dart:async';

import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group(WatchedValue, () {
    late WatchedValue<int> watched;

    setUp(() => watched = WatchedValue(1));
    tearDown(() => watched.close());

    test('a watcher gets the current value, then every change', () async {
      final values = watched.watch().take(3).toList();

      watched
        ..value = 2
        ..value = 2;

      expect(await values, [1, 2, 2]);
    });

    test('notify sends the current value again', () async {
      final values = watched.watch().take(2).toList();

      watched.notify();

      expect(await values, [1, 1]);
    });

    test('a late watcher starts from the latest value', () async {
      watched.value = 3;

      expect(await watched.watch().first, 3);
    });

    test('errors reach watchers and keep the value', () async {
      final events = <Object>[];
      final subscription = watched.watch().listen(
        events.add,
        onError: events.add,
      );
      addTearDown(subscription.cancel);
      final error = StateError('Failed.');

      watched.addError(error);
      await pumpEventQueue();

      expect(events, [1, error]);
      expect(watched.value, 1);
    });

    test('close ends every watch', () async {
      final done = expectLater(watched.watch(), emitsInOrder([1, emitsDone]));
      await pumpEventQueue();

      await watched.close();

      await done;
    });

    test('a value set after close is kept but not sent', () async {
      await watched.close();

      watched.value = 4;

      expect(watched.value, 4);
      expect(await watched.watch().toList(), [4]);
    });
  });
}

Future<void> pumpEventQueue() => Future<void>.delayed(Duration.zero);
