import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// How long [waitUntil] and [firstWithin] wait before they fail the test.
const defaultWaitTimeout = Duration(seconds: 2);

/// Waits until [condition] holds, checking after each turn of the event loop.
///
/// Fails the test if [timeout] passes first. For `test`, not `testWidgets`:
/// fake time never advances the deadline, so use `tester.pump` there.
Future<void> waitUntil(
  bool Function() condition, {
  Duration timeout = defaultWaitTimeout,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Timed out waiting for a test condition.');
    }
    await Future<void>.delayed(Duration.zero);
  }
}

/// The first value of [stream] that matches [test].
///
/// Fails the test if [timeout] passes first. The failure includes
/// [describeCurrent], such as the current state of a bloc, when given.
Future<T> firstWithin<T>(
  Stream<T> stream,
  bool Function(T value) test, {
  Duration timeout = defaultWaitTimeout,
  Object? Function()? describeCurrent,
}) {
  return stream
      .firstWhere(test)
      .timeout(
        timeout,
        onTimeout: () => throw TestFailure(
          'Timed out waiting for a matching value'
          '${describeCurrent == null ? '' : '; current: ${describeCurrent()}'}.',
        ),
      );
}
