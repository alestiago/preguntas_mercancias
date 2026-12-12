import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/entitlements/cubit/entitlements_cubit.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group('EntitlementsCubit', () {
    test('owns nothing until purchases are connected', () async {
      final cubit = EntitlementsCubit(
        settingsRepository: FakeSettingsRepository.closedAfterTest(),
        allowsOverride: true,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state, const EntitlementsState());
      expect(await cubit.current(), isEmpty);
    });

    test('uses the developer override when it is allowed', () async {
      final cubit = EntitlementsCubit(
        settingsRepository: FakeSettingsRepository.closedAfterTest(
          entitlementOverride: {Entitlement.premium},
        ),
        allowsOverride: true,
      );
      addTearDown(cubit.close);
      await pumpEventQueue();

      expect(cubit.state.developerOverride, {Entitlement.premium});
      expect(await cubit.current(), {Entitlement.premium});
    });

    test(
      'ignores the override when it is not allowed, as in release',
      () async {
        final cubit = EntitlementsCubit(
          settingsRepository: FakeSettingsRepository.closedAfterTest(
            entitlementOverride: {Entitlement.premium},
          ),
          allowsOverride: false,
        );
        addTearDown(cubit.close);
        await pumpEventQueue();

        expect(cubit.state.developerOverride, isNull);
        expect(await cubit.current(), isEmpty);
      },
    );

    test('saves a new override and follows it', () async {
      final settings = FakeSettingsRepository.closedAfterTest();
      final cubit = EntitlementsCubit(
        settingsRepository: settings,
        allowsOverride: true,
      );
      addTearDown(cubit.close);

      await cubit.setOverride({Entitlement.premium});
      await pumpEventQueue();
      expect(settings.entitlementOverride, {Entitlement.premium});
      expect(await cubit.current(), {Entitlement.premium});

      await cubit.setOverride(const {});
      await pumpEventQueue();
      expect(await cubit.current(), isEmpty);
      expect(cubit.state.developerOverride, isEmpty);

      await cubit.setOverride(null);
      await pumpEventQueue();
      expect(cubit.state.developerOverride, isNull);
    });

    test('reports a failed write and keeps the override', () async {
      final settings = FakeSettingsRepository.closedAfterTest()
        ..entitlementOverrideWriteError = StateError('disk full');
      final observer = _ErrorRecorder();
      final previousObserver = Bloc.observer;
      Bloc.observer = observer;
      addTearDown(() => Bloc.observer = previousObserver);
      final cubit = EntitlementsCubit(
        settingsRepository: settings,
        allowsOverride: true,
      );
      addTearDown(cubit.close);

      await cubit.setOverride({Entitlement.premium});
      await pumpEventQueue();

      expect(observer.errors, [isA<StateError>()]);
      expect(cubit.state.developerOverride, isNull);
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
