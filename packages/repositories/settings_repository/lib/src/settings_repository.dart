/// The device's preferences: whether answers are shuffled, and whether
/// onboarding was completed (ADR 0011).
///
/// Future-returning operations surface storage failures to their caller.
/// Watch operations surface failures as stream errors. The component that
/// creates the repository owns it and must call [close] after all consumers
/// have stopped listening; injected feature state objects must not close it.
abstract interface class SettingsRepository {
  /// Emits the current answer-shuffle preference on subscription, then
  /// successful writes made through this repository. Without a saved
  /// value, it emits the implementation's documented default.
  ///
  /// Read and write failures are emitted or returned as errors. Changes made
  /// outside this repository are not observed automatically.
  Stream<bool> watchAnswerShuffleEnabled();

  /// Persists [enabled] before emitting it to watchers.
  Future<void> setAnswerShuffleEnabled(bool enabled);

  /// Loads whether the user has finished or skipped onboarding.
  ///
  /// Returns `false` when no value was saved.
  Future<bool> loadOnboardingCompleted();

  /// Persists whether onboarding is completed.
  ///
  /// Throws when the value could not be persisted.
  Future<void> setOnboardingCompleted(bool completed);

  /// Releases the resources the repository owns.
  ///
  /// Consumers must cancel subscriptions and stop using the repository first.
  Future<void> close();
}
