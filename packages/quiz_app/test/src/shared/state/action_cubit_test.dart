import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/shared/state/action_cubit.dart';

void main() {
  group(ActionCubit, () {
    late ActionCubit cubit;

    setUp(() => cubit = ActionCubit());
    tearDown(() => cubit.close());

    test('is busy while an action runs, then succeeds', () async {
      final action = Completer<void>();

      final run = cubit.run(() => action.future);
      expect(cubit.state, ActionStatus.inProgress);
      expect(cubit.isBusy, isTrue);

      action.complete();

      expect(await run, isTrue);
      expect(cubit.state, ActionStatus.success);
    });

    test('ignores a request while another runs', () async {
      final action = Completer<void>();
      var calls = 0;
      Future<void> count() {
        calls += 1;
        return action.future;
      }

      final first = cubit.run(count);
      expect(await cubit.run(count), isFalse);
      expect(calls, 1);

      action.complete();
      expect(await first, isTrue);
    });

    test('fails when the action throws', () async {
      expect(await cubit.run(() async => throw StateError('Failed.')), isFalse);
      expect(cubit.state, ActionStatus.failure);
    });

    test('runs again after a failure', () async {
      await cubit.run(() async => throw StateError('Failed.'));

      expect(await cubit.run(() async {}), isTrue);
      expect(cubit.state, ActionStatus.success);
    });
  });
}
