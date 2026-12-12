import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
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
       _entitlementOverrideKey = '$keyPrefix.developer_entitlement_override',
       _loadPreferences = loadPreferences ?? SharedPreferences.getInstance,
       _writeBool = writeBool ?? _setBool;

  // Prefixed, because apps that share a web origin share preferences.
  final String _answerShuffleEnabledKey;
  final String _onboardingCompletedKey;

  /// The ids of the overriding entitlements, or absent for none.
  final String _entitlementOverrideKey;
  final LoadSharedPreferences _loadPreferences;
  final WriteSharedPreferencesBool _writeBool;
  Future<SharedPreferences>? _preferencesFuture;

  /// Read from the preferences on first use, then kept up to date by
  /// [setAnswerShuffleEnabled].
  Future<WatchedValue<bool>>? _answerShuffleEnabledFuture;

  /// Read from the preferences on first use, then kept up to date by
  /// [setEntitlementOverride].
  Future<WatchedValue<Set<Entitlement>?>>? _entitlementOverrideFuture;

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
  Stream<Set<Entitlement>?> watchEntitlementOverride() {
    return Stream.fromFuture(_entitlementOverride)
        .asyncExpand((entitlementOverride) => entitlementOverride.watch());
  }

  @override
  Future<void> setEntitlementOverride(Set<Entitlement>? entitlements) async {
    final preferences = await _preferences;
    final didWrite = entitlements == null
        ? await preferences.remove(_entitlementOverrideKey)
        : await preferences.setStringList(_entitlementOverrideKey, [
            for (final entitlement in entitlements) entitlement.id,
          ]);
    if (!didWrite) {
      throw StateError('Could not persist the entitlement override.');
    }

    (await _entitlementOverride).value = entitlements == null
        ? null
        : Set.unmodifiable(entitlements);
  }

  @override
  Future<void> close() async {
    await Future.wait([
      _closeWatched(_answerShuffleEnabledFuture),
      _closeWatched(_entitlementOverrideFuture),
    ]);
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

  Future<WatchedValue<Set<Entitlement>?>> get _entitlementOverride {
    return _entitlementOverrideFuture ??= _preferences.then((preferences) {
      final ids = preferences.getStringList(_entitlementOverrideKey);
      if (ids == null) {
        return WatchedValue<Set<Entitlement>?>(null);
      }
      // An id this version doesn't know, from a newer build, is left out.
      return WatchedValue<Set<Entitlement>?>(
        Set.unmodifiable({
          for (final entitlement in Entitlement.values)
            if (ids.contains(entitlement.id)) entitlement,
        }),
      );
    });
  }

  static Future<bool> _setBool(
    SharedPreferences preferences,
    String key,
    bool value,
  ) {
    return preferences.setBool(key, value);
  }
}
