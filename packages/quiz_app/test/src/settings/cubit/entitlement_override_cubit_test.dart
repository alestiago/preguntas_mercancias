import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/settings/cubit/entitlement_override_cubit.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group('EntitlementOverrideCubit', () {
    test('starts with the saved override', () async {
      final cubit = EntitlementOverrideCubit(
        entitlementRepository: FakeEntitlementRepository.closedAfterTest(
          entitlementOverride: {Entitlement.premium},
        ),
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state, {Entitlement.premium});
    });

    test('is null without one', () async {
      final cubit = EntitlementOverrideCubit(
        entitlementRepository: FakeEntitlementRepository.closedAfterTest(),
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state, isNull);
    });

    test('saves a new override and follows it', () async {
      final repository = FakeEntitlementRepository.closedAfterTest();
      final cubit = EntitlementOverrideCubit(entitlementRepository: repository);
      addTearDown(cubit.close);

      await cubit.setOverride({Entitlement.premium});
      await pumpEventQueue();
      expect(repository.entitlementOverride, {Entitlement.premium});
      expect(cubit.state, {Entitlement.premium});

      await cubit.setOverride(const {});
      await pumpEventQueue();
      expect(cubit.state, isEmpty);

      await cubit.setOverride(null);
      await pumpEventQueue();
      expect(cubit.state, isNull);
    });

    test('reports a failed write and keeps the override', () async {
      final repository = FakeEntitlementRepository.closedAfterTest()
        ..overrideWriteError = StateError('disk full');
      final observer = _ErrorRecorder();
      final previousObserver = Bloc.observer;
      Bloc.observer = observer;
      addTearDown(() => Bloc.observer = previousObserver);
      final cubit = EntitlementOverrideCubit(entitlementRepository: repository);
      addTearDown(cubit.close);

      await cubit.setOverride({Entitlement.premium});
      await pumpEventQueue();

      expect(observer.errors, [isA<StateError>()]);
      expect(cubit.state, isNull);
    });
  });
}

final class _ErrorRecorder extends BlocObserver {
  final List<Object> errors = [];

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(bloc, error, stackTrace);
  }
}
