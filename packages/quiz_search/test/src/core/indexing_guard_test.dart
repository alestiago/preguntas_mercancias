import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/src/core/indexing_guard.dart';

void main() {
  late IndexingGuard<Object> guard;
  late List<Object> indexed;
  late Completer<void> current;

  setUp(() {
    guard = IndexingGuard<Object>();
    indexed = [];
  });

  Future<void> index(Object source) {
    indexed.add(source);
    current = Completer<void>();
    return current.future;
  }

  test('has nothing running before the first indexing', () {
    expect(guard.running, isNull);
  });

  test('shares the indexing of the same source', () async {
    final source = Object();

    final first = guard.ensure(source, index);
    final second = guard.ensure(source, index);
    current.complete();
    await Future.wait([first, second]);

    expect(indexed, [source]);
    expect(identical(first, second), isTrue);
    expect(identical(guard.running, first), isTrue);
  });

  test('indexes again for another source', () async {
    final first = Object();
    final second = Object();

    unawaited(guard.ensure(first, index));
    current.complete();
    unawaited(guard.ensure(second, index));
    current.complete();
    await guard.running;

    expect(indexed, [first, second]);
  });

  test('forgets a failed indexing, so the next call retries', () async {
    final source = Object();

    final failed = guard.ensure(source, index);
    current.completeError(StateError('Disk full.'));
    await expectLater(failed, throwsStateError);
    expect(guard.running, isNull);

    final retried = guard.ensure(source, index);
    current.complete();
    await retried;

    expect(indexed, [source, source]);
  });
}
