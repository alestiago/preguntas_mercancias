import 'package:flutter_test/flutter_test.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesSettingsRepository', () {
    late SharedPreferencesSettingsRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = SharedPreferencesSettingsRepository(keyPrefix: 'app');
    });

    tearDown(() => repository.close());

    test('defaults answer shuffle to enabled', () async {
      expect(await repository.watchAnswerShuffleEnabled().first, isTrue);
    });

    test('persists answer shuffle preference', () async {
      await repository.setAnswerShuffleEnabled(false);

      expect(await repository.watchAnswerShuffleEnabled().first, isFalse);
    });

    test('emits updates to watchers', () async {
      final values = <bool>[];
      final subscription = repository.watchAnswerShuffleEnabled().listen(
        values.add,
      );
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      await repository.setAnswerShuffleEnabled(false);
      await pumpEventQueue();

      expect(values, [true, false]);
    });

    test('does not lose a write during subscription startup', () async {
      final valuesFuture = repository
          .watchAnswerShuffleEnabled()
          .take(2)
          .toList();

      await repository.setAnswerShuffleEnabled(false);

      expect(await valuesFuture, [true, false]);
    });

    test('late subscribers receive the current value', () async {
      await repository.setAnswerShuffleEnabled(false);

      expect(await repository.watchAnswerShuffleEnabled().first, isFalse);
    });

    test('does not publish an unsuccessful write', () async {
      final failingRepository = SharedPreferencesSettingsRepository(
        keyPrefix: 'app',
        writeBool: (_, _, _) async => false,
      );
      addTearDown(failingRepository.close);
      final values = <bool>[];
      final subscription = failingRepository.watchAnswerShuffleEnabled().listen(
        values.add,
      );
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      await expectLater(
        failingRepository.setAnswerShuffleEnabled(false),
        throwsStateError,
      );
      await pumpEventQueue();

      expect(values, [true]);
      expect(await failingRepository.watchAnswerShuffleEnabled().first, isTrue);
    });

    group('onboarding completed', () {
      test('defaults to false', () async {
        expect(await repository.loadOnboardingCompleted(), isFalse);
      });

      test('persists across repository instances', () async {
        await repository.setOnboardingCompleted(true);

        final otherRepository = SharedPreferencesSettingsRepository(
          keyPrefix: 'app',
        );
        addTearDown(otherRepository.close);

        expect(await otherRepository.loadOnboardingCompleted(), isTrue);
      });

      test('throws and keeps the previous value on a failed write', () async {
        final failingRepository = SharedPreferencesSettingsRepository(
          keyPrefix: 'app',
          writeBool: (_, _, _) async => false,
        );
        addTearDown(failingRepository.close);

        await expectLater(
          failingRepository.setOnboardingCompleted(true),
          throwsStateError,
        );

        expect(await failingRepository.loadOnboardingCompleted(), isFalse);
      });

      test('does not affect the answer shuffle preference', () async {
        await repository.setOnboardingCompleted(true);

        expect(await repository.watchAnswerShuffleEnabled().first, isTrue);
      });
    });

    test('closes active watchers when disposed', () async {
      final done = expectLater(
        repository.watchAnswerShuffleEnabled(),
        emitsInOrder([true, emitsDone]),
      );

      await pumpEventQueue();
      await repository.close();

      await done;
    });
  });
}
