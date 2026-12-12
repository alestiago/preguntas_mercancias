import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:settings_repository/settings_repository.dart';

/// A [SettingsRepository] in memory, with the same contract: current value
/// first, then each write.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    bool answerShuffleEnabled = true,
    this.onboardingCompleted = false,
    Set<Entitlement>? entitlementOverride,
  }) : _answerShuffleEnabled = WatchedValue(answerShuffleEnabled),
       _entitlementOverride = WatchedValue(entitlementOverride);

  /// A repository that is closed when the current test ends.
  factory FakeSettingsRepository.closedAfterTest({
    bool answerShuffleEnabled = true,
    bool onboardingCompleted = false,
    Set<Entitlement>? entitlementOverride,
  }) {
    final repository = FakeSettingsRepository(
      answerShuffleEnabled: answerShuffleEnabled,
      onboardingCompleted: onboardingCompleted,
      entitlementOverride: entitlementOverride,
    );
    addTearDown(repository.close);
    return repository;
  }

  final WatchedValue<bool> _answerShuffleEnabled;
  final WatchedValue<Set<Entitlement>?> _entitlementOverride;

  /// The stored answer-shuffle preference. Tests read it to assert what was
  /// persisted: awaiting a watch in a widget test's fake time never ends.
  bool get answerShuffleEnabled => _answerShuffleEnabled.value;

  /// The stored entitlement override, or null. Tests read it to assert what
  /// was persisted.
  Set<Entitlement>? get entitlementOverride => _entitlementOverride.value;

  /// When set, [setEntitlementOverride] throws this error without storing.
  Object? entitlementOverrideWriteError;

  /// The stored onboarding flag. Tests read it to assert what was persisted.
  bool onboardingCompleted;

  /// When set, [loadOnboardingCompleted] throws this error.
  Object? onboardingLoadError;

  /// When set, [setOnboardingCompleted] throws this error without storing.
  Object? onboardingWriteError;

  /// How many times [setOnboardingCompleted] was called.
  int onboardingWriteCount = 0;
  int closeCallCount = 0;

  @override
  Stream<bool> watchAnswerShuffleEnabled() => _answerShuffleEnabled.watch();

  @override
  Future<void> setAnswerShuffleEnabled(bool enabled) async {
    _answerShuffleEnabled.value = enabled;
  }

  @override
  Future<bool> loadOnboardingCompleted() async {
    if (onboardingLoadError case final error?) {
      throw error;
    }
    return onboardingCompleted;
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    onboardingWriteCount += 1;
    if (onboardingWriteError case final error?) {
      throw error;
    }
    onboardingCompleted = completed;
  }

  @override
  Stream<Set<Entitlement>?> watchEntitlementOverride() =>
      _entitlementOverride.watch();

  @override
  Future<void> setEntitlementOverride(Set<Entitlement>? entitlements) async {
    if (entitlementOverrideWriteError case final error?) {
      throw error;
    }
    _entitlementOverride.value = entitlements;
  }

  void emitError(Object error, [StackTrace? stackTrace]) {
    _answerShuffleEnabled.addError(error, stackTrace);
  }

  @override
  Future<void> close() {
    closeCallCount += 1;
    return Future.wait([
      _answerShuffleEnabled.close(),
      _entitlementOverride.close(),
    ]);
  }
}
