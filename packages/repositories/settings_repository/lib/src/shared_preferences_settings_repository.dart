import 'package:dart_kit/dart_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_repository.dart';

typedef LoadSharedPreferences = Future<SharedPreferences> Function();
typedef WriteSharedPreferencesBool = Future<bool> Function(
  SharedPreferences preferences,
  String key,
  bool value,
);

/// [SettingsRepository] over shared preferences, its data client. Keys start
/// with the app's prefix.
final class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository({
    required String keyPrefix,
    LoadSharedPreferences? loadPreferences,
    WriteSharedPreferencesBool? writeBool,
  }) : _answerShuffleEnabledKey = '$keyPrefix.answer_shuffle_enabled',
       _onboardingCompletedKey = '$keyPrefix.onboarding_completed',
       _loadPreferences = loadPreferences ?? SharedPreferences.getInstance,
       _writeBool = writeBool ?? _setBool;

  // Prefixed, because apps that share a web origin share preferences.
  final String _answerShuffleEnabledKey;
  final String _onboardingCompletedKey;

  final LoadSharedPreferences _loadPreferences;
  final WriteSharedPreferencesBool _writeBool;
  Future<SharedPreferences>? _preferencesFuture;

  /// Read from the preferences on first use, then kept up to date by
  /// [setAnswerShuffleEnabled].
  Future<WatchedValue<bool>>? _answerShuffleEnabledFuture;

  @override
  Stream<bool> watchAnswerShuffleEnabled() {
    return Stream.fromFuture(_answerShuffleEnabled)
        .asyncExpand((answerShuffleEnabled) => answerShuffleEnabled.watch());
  }

  @override
  Future<void> setAnswerShuffleEnabled(bool enabled) async {
    final preferences = await _preferences;
    final didWrite = await _writeBool(
      preferences,
      _answerShuffleEnabledKey,
      enabled,
    );
    if (!didWrite) {
      throw StateError('Could not persist the answer shuffle preference.');
    }

    (await _answerShuffleEnabled).value = enabled;
  }

  @override
  Future<bool> loadOnboardingCompleted() async {
    final preferences = await _preferences;
    return preferences.getBool(_onboardingCompletedKey) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    final preferences = await _preferences;
    final didWrite = await _writeBool(
      preferences,
      _onboardingCompletedKey,
      completed,
    );
    if (!didWrite) {
      throw StateError('Could not persist the onboarding completion flag.');
    }
  }

  @override
  Future<void> close() async {
    await _closeWatched(_answerShuffleEnabledFuture);
  }

  static Future<void> _closeWatched<T>(Future<WatchedValue<T>>? loading) async {
    if (loading == null) {
      return;
    }
    final WatchedValue<T> watched;
    try {
      watched = await loading;
    } on Object {
      // It never loaded, so nobody watches it.
      return;
    }
    await watched.close();
  }

  Future<SharedPreferences> get _preferences {
    return _preferencesFuture ??= _loadPreferences();
  }

  Future<WatchedValue<bool>> get _answerShuffleEnabled {
    return _answerShuffleEnabledFuture ??= _preferences.then(
      (preferences) =>
          WatchedValue(preferences.getBool(_answerShuffleEnabledKey) ?? true),
    );
  }

  static Future<bool> _setBool(
    SharedPreferences preferences,
    String key,
    bool value,
  ) {
    return preferences.setBool(key, value);
  }
}
