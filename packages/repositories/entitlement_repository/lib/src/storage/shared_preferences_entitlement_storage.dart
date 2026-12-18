import 'dart:convert';

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/purchase.dart';
import 'entitlement_storage.dart';

typedef LoadSharedPreferences = Future<SharedPreferences> Function();

/// [EntitlementStorage] over shared preferences, as JSON. Keys start with the
/// app's prefix.
///
/// Uses are kept here, not in the quiz database, so resetting the progress
/// doesn't give the free uses back.
///
/// The JSON field names, like the ids in them, are stored user data: never
/// rename one after a release.
final class SharedPreferencesEntitlementStorage implements EntitlementStorage {
  SharedPreferencesEntitlementStorage({
    required String keyPrefix,
    LoadSharedPreferences? loadPreferences,
    ({String userId, String bankId})? webAccount,
  }) : _purchasesKey = webAccount == null
           ? '$keyPrefix.purchases'
           : '$keyPrefix.purchases.web.${base64Url.encode(utf8.encode(jsonEncode([webAccount.bankId, webAccount.userId])))}',
       _featureUsesKey = '$keyPrefix.feature_uses',
       // The key SettingsRepository used before the override moved here, so a
       // developer's choice survives.
       _overrideKey = '$keyPrefix.developer_entitlement_override',
       _loadPreferences = cacheSuccessfulFuture(
         loadPreferences ?? SharedPreferences.getInstance,
       );

  // Prefixed, because apps that share a web origin share preferences.
  final String _purchasesKey;
  final String _featureUsesKey;
  final String _overrideKey;
  final LoadSharedPreferences _loadPreferences;

  @override
  Future<List<Purchase>> loadPurchases() async {
    final preferences = await _loadPreferences();
    final saved = _decode(preferences.getString(_purchasesKey));
    if (saved is! List<Object?>) {
      return const [];
    }
    return List.unmodifiable([
      for (final entry in saved) ?_purchaseFromJson(entry),
    ]);
  }

  @override
  Future<void> savePurchases(List<Purchase> purchases) async {
    final preferences = await _loadPreferences();
    final didWrite = await preferences.setString(
      _purchasesKey,
      jsonEncode([for (final purchase in purchases) _purchaseToJson(purchase)]),
    );
    if (!didWrite) {
      throw StateError('Could not persist the purchases.');
    }
  }

  @override
  Future<Map<Feature, List<DateTime>>> loadFeatureUses() async {
    final preferences = await _loadPreferences();
    final saved = _savedFeatureUses(preferences);
    return Map.unmodifiable({
      for (final feature in Feature.values)
        if (saved[feature.id] case final List<Object?> dates)
          feature: List<DateTime>.unmodifiable([
            for (final date in dates) ?_date(date),
          ]),
    });
  }

  @override
  Future<void> recordFeatureUse(Feature feature, DateTime at) async {
    final preferences = await _loadPreferences();
    final saved = _savedFeatureUses(preferences);
    final dates = switch (saved[feature.id]) {
      final List<Object?> dates => dates,
      _ => const <Object?>[],
    };
    final didWrite = await preferences.setString(
      _featureUsesKey,
      jsonEncode({
        ...saved,
        feature.id: [...dates, at.toUtc().toIso8601String()],
      }),
    );
    if (!didWrite) {
      throw StateError('Could not persist the use of ${feature.id}.');
    }
  }

  @override
  Future<Set<Entitlement>?> loadOverride() async {
    final preferences = await _loadPreferences();
    final ids = preferences.getStringList(_overrideKey);
    if (ids == null) {
      return null;
    }
    // An id this version doesn't know, from a newer build, is left out.
    return Set.unmodifiable({for (final id in ids) ?Entitlement.tryParse(id)});
  }

  @override
  Future<void> saveOverride(Set<Entitlement>? entitlements) async {
    final preferences = await _loadPreferences();
    final didWrite = entitlements == null
        ? await preferences.remove(_overrideKey)
        : await preferences.setStringList(_overrideKey, [
            for (final entitlement in entitlements) entitlement.id,
          ]);
    if (!didWrite) {
      throw StateError('Could not persist the entitlement override.');
    }
  }

  /// The saved uses by feature id, or none when absent or unreadable.
  Map<String, Object?> _savedFeatureUses(SharedPreferences preferences) {
    return switch (_decode(preferences.getString(_featureUsesKey))) {
      final Map<String, Object?> saved => saved,
      _ => const {},
    };
  }

  /// The decoded JSON, or null when absent or unreadable.
  static Object? _decode(String? json) {
    if (json == null) {
      return null;
    }
    try {
      return jsonDecode(json);
    } on FormatException {
      return null;
    }
  }

  static Map<String, Object?> _purchaseToJson(Purchase purchase) => {
    'entitlement': purchase.entitlement.id,
    'store': purchase.store.id,
    'purchased_at': ?purchase.purchasedAt?.toUtc().toIso8601String(),
    'order_id': ?purchase.orderId,
    'transaction_id': ?purchase.transactionId,
    'ends_at': ?purchase.endsAt?.toUtc().toIso8601String(),
  };

  /// The purchase in [json], or null when this version can't read it, such as
  /// an entitlement or a store from a newer build.
  static Purchase? _purchaseFromJson(Object? json) {
    if (json case {
      'entitlement': final String entitlementId,
      'store': final String storeId,
    }) {
      final entitlement = Entitlement.tryParse(entitlementId);
      final store = StorePlatform.tryParse(storeId);
      if (entitlement == null || store == null) {
        return null;
      }
      return Purchase(
        entitlement: entitlement,
        store: store,
        purchasedAt: _date(json['purchased_at']),
        orderId: _string(json['order_id']),
        transactionId: _string(json['transaction_id']),
        // Saved by builds that know how long a purchase lasts. Before them,
        // nothing was sold that ends.
        endsAt: _date(json['ends_at']),
      );
    }
    return null;
  }

  static String? _string(Object? json) => json is String ? json : null;

  static DateTime? _date(Object? json) =>
      json is String ? DateTime.tryParse(json) : null;
}
