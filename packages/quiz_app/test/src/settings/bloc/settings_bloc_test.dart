import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/settings/bloc/settings_bloc.dart';

import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:settings_repository/settings_repository.dart';

void main() {
  test('SettingsState uses value equality', () {
    expect(
      const SettingsLoaded(answerShuffleEnabled: true),
      const SettingsLoaded(answerShuffleEnabled: true),
    );
    expect(
      const SettingsLoaded(answerShuffleEnabled: false),
      isNot(const SettingsLoaded(answerShuffleEnabled: true)),
    );
    expect(const SettingsLoading(), const SettingsLoading());
  });

  group('SettingsBloc', () {
    FakeSettingsRepository? settingsRepository;

    blocTest<SettingsBloc, SettingsState>(
      'loads the persisted answer shuffle preference',
      setUp: () {
        settingsRepository = FakeSettingsRepository.closedAfterTest(
          answerShuffleEnabled: false,
        );
      },
      build: () => SettingsBloc(settingsRepository: settingsRepository!),
      expect: () => [
        isA<SettingsLoaded>().having(
          (state) => state.answerShuffleEnabled,
          'answer shuffle enabled',
          isFalse,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'persists answer shuffle toggles',
      setUp: () {
        settingsRepository = FakeSettingsRepository.closedAfterTest();
      },
      build: () => SettingsBloc(settingsRepository: settingsRepository!),
      act: (bloc) async {
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AnswerShuffleToggled(false));
      },
      expect: () => [
        isA<SettingsLoaded>().having(
          (state) => state.answerShuffleEnabled,
          'initial answer shuffle enabled',
          isTrue,
        ),
        isA<SettingsLoaded>().having(
          (state) => state.answerShuffleEnabled,
          'answer shuffle enabled',
          isFalse,
        ),
      ],
      verify: (_) async {
        expect(settingsRepository!.answerShuffleEnabled, isFalse);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'reflects changes made outside the bloc',
      setUp: () {
        settingsRepository = FakeSettingsRepository.closedAfterTest();
      },
      build: () => SettingsBloc(settingsRepository: settingsRepository!),
      seed: () => const SettingsLoaded(answerShuffleEnabled: true),
      act: (_) => settingsRepository!.setAnswerShuffleEnabled(false),
      expect: () => [
        isA<SettingsLoaded>().having(
          (state) => state.answerShuffleEnabled,
          'answer shuffle enabled',
          isFalse,
        ),
      ],
    );

    test('persists rapid toggles in event order', () async {
      final controlledStore = _ControlledSettingsStore();
      final bloc = SettingsBloc(settingsRepository: controlledStore);
      addTearDown(() async {
        await bloc.close();
        await controlledStore.close();
      });

      bloc.add(const AnswerShuffleToggled(false));
      bloc.add(const AnswerShuffleToggled(true));

      await waitUntil(() => controlledStore.writeCalls.length == 1);
      expect(controlledStore.writeCalls, [false]);

      controlledStore.completeWrite(0);
      await waitUntil(() => controlledStore.writeCalls.length == 2);
      expect(controlledStore.writeCalls, [false, true]);

      controlledStore.completeWrite(1);
      await waitUntil(
        () => bloc.state is SettingsLoaded && bloc.state.answerShuffleEnabled,
      );

      expect(controlledStore.answerShuffleEnabled, isTrue);
    });

    test('surfaces observation errors', () async {
      final observedStore = FakeSettingsRepository();
      final bloc = SettingsBloc(settingsRepository: observedStore);
      addTearDown(() async {
        await bloc.close();
        await observedStore.close();
      });
      await waitUntil(() => bloc.state is SettingsLoaded);

      final failureFuture = firstWithin(
        bloc.stream,
        (state) => state is SettingsLoadFailure,
      );
      final error = StateError('Settings watch failed.');
      observedStore.emitError(error);

      expect(await failureFuture, SettingsLoadFailure(error));
    });

    test('closing the bloc cancels its settings observation', () async {
      final observedStore = _TrackedSettingsStore();
      final bloc = SettingsBloc(settingsRepository: observedStore);

      await waitUntil(() => bloc.state is SettingsLoaded);
      await bloc.close();

      expect(observedStore.watchCancellationCount, 1);
      await observedStore.close();
    });

    group('onboarding', () {
      blocTest<SettingsBloc, SettingsState>(
        'loads the persisted onboarding flag',
        setUp: () {
          settingsRepository = FakeSettingsRepository.closedAfterTest(
            onboardingCompleted: false,
          );
        },
        build: () => SettingsBloc(settingsRepository: settingsRepository!),
        expect: () => [
          const SettingsLoaded(
            answerShuffleEnabled: true,
            onboardingCompleted: false,
          ),
        ],
      );

      blocTest<SettingsBloc, SettingsState>(
        'treats an unreadable flag as completed',
        setUp: () {
          settingsRepository = FakeSettingsRepository.closedAfterTest()
            ..onboardingLoadError = StateError('read failed');
        },
        build: () => SettingsBloc(settingsRepository: settingsRepository!),
        expect: () => [
          const SettingsLoaded(
            answerShuffleEnabled: true,
            onboardingCompleted: true,
          ),
        ],
        errors: () => [isA<StateError>()],
      );

      blocTest<SettingsBloc, SettingsState>(
        'persists completion and emits it',
        setUp: () {
          settingsRepository = FakeSettingsRepository.closedAfterTest(
            onboardingCompleted: false,
          );
        },
        build: () => SettingsBloc(settingsRepository: settingsRepository!),
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const OnboardingCompleted());
        },
        expect: () => [
          const SettingsLoaded(
            answerShuffleEnabled: true,
            onboardingCompleted: false,
          ),
          const SettingsLoaded(
            answerShuffleEnabled: true,
            onboardingCompleted: true,
          ),
        ],
        verify: (_) {
          expect(settingsRepository!.onboardingCompleted, isTrue);
        },
      );

      blocTest<SettingsBloc, SettingsState>(
        'still emits completion when the write fails',
        setUp: () {
          settingsRepository = FakeSettingsRepository.closedAfterTest(
            onboardingCompleted: false,
          )..onboardingWriteError = StateError('write failed');
        },
        build: () => SettingsBloc(settingsRepository: settingsRepository!),
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const OnboardingCompleted());
        },
        expect: () => [
          const SettingsLoaded(
            answerShuffleEnabled: true,
            onboardingCompleted: false,
          ),
          const SettingsLoaded(
            answerShuffleEnabled: true,
            onboardingCompleted: true,
          ),
        ],
        errors: () => [isA<StateError>()],
        verify: (_) {
          expect(settingsRepository!.onboardingCompleted, isFalse);
        },
      );

      blocTest<SettingsBloc, SettingsState>(
        'keeps completion when answer shuffle changes later',
        setUp: () {
          settingsRepository = FakeSettingsRepository.closedAfterTest(
            onboardingCompleted: false,
          );
        },
        build: () => SettingsBloc(settingsRepository: settingsRepository!),
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const OnboardingCompleted());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const AnswerShuffleToggled(false));
        },
        skip: 2,
        expect: () => [
          const SettingsLoaded(
            answerShuffleEnabled: false,
            onboardingCompleted: true,
          ),
        ],
      );
    });
  });
}

final class _ControlledSettingsStore implements SettingsRepository {
  final StreamController<bool> _controller = StreamController.broadcast();
  final List<Completer<void>> _pendingWrites = [];
  final List<bool> writeCalls = [];
  bool answerShuffleEnabled = true;

  @override
  Stream<bool> watchAnswerShuffleEnabled() async* {
    yield answerShuffleEnabled;
    yield* _controller.stream;
  }

  @override
  Future<void> setAnswerShuffleEnabled(bool enabled) async {
    writeCalls.add(enabled);
    final completer = Completer<void>();
    _pendingWrites.add(completer);
    await completer.future;
    answerShuffleEnabled = enabled;
    _controller.add(enabled);
  }

  bool onboardingCompleted = false;

  @override
  Future<bool> loadOnboardingCompleted() async => onboardingCompleted;

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    onboardingCompleted = completed;
  }

  @override
  Stream<Set<Entitlement>?> watchEntitlementOverride() => Stream.value(null);

  @override
  Future<void> setEntitlementOverride(Set<Entitlement>? entitlements) async {}

  void completeWrite(int index) => _pendingWrites[index].complete();

  @override
  Future<void> close() => _controller.close();
}

final class _TrackedSettingsStore extends FakeSettingsRepository {
  _TrackedSettingsStore() {
    _watchController = StreamController<bool>(
      onListen: () => _watchController.add(true),
      onCancel: () => watchCancellationCount += 1,
    );
  }

  late final StreamController<bool> _watchController;
  int watchCancellationCount = 0;

  @override
  Stream<bool> watchAnswerShuffleEnabled() => _watchController.stream;

  @override
  Future<void> close() async {
    await _watchController.close();
    await super.close();
  }
}
