import 'dart:convert';

import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'affiliate.dart';
import 'purchase.dart';
import 'purchase_storage.dart';

typedef LoadSharedPreferences = Future<SharedPreferences> Function();

/// [PurchaseStorage] over shared preferences, as JSON. Keys start with the
/// app's prefix.
///
/// The JSON field names, like the ids in them, are stored user data: never
/// rename one after a release.
final class SharedPreferencesPurchaseStorage implements PurchaseStorage {
  SharedPreferencesPurchaseStorage({
    required String keyPrefix,
    LoadSharedPreferences? loadPreferences,
  }) : _purchasesKey = '$keyPrefix.purchases',
       _affiliateKey = '$keyPrefix.affiliate',
       _loadPreferences = loadPreferences ?? SharedPreferences.getInstance;

  // Prefixed, because apps that share a web origin share preferences.
  final String _purchasesKey;
  final String _affiliateKey;
  final LoadSharedPreferences _loadPreferences;
  Future<SharedPreferences>? _preferencesFuture;

  @override
  Future<List<Purchase>> loadPurchases() async {
    final preferences = await _preferences;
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
    final preferences = await _preferences;
    final didWrite = await preferences.setString(
      _purchasesKey,
      jsonEncode([for (final purchase in purchases) _purchaseToJson(purchase)]),
    );
    if (!didWrite) {
      throw StateError('Could not persist the purchases.');
    }
  }

  @override
  Future<Affiliate?> loadAffiliate() async {
    final preferences = await _preferences;
    return _affiliateFromJson(_decode(preferences.getString(_affiliateKey)));
  }

  @override
  Future<void> saveAffiliate(Affiliate? affiliate) async {
    final preferences = await _preferences;
    final didWrite = affiliate == null
        ? await preferences.remove(_affiliateKey)
        : await preferences.setString(
            _affiliateKey,
            jsonEncode({
              'code': affiliate.code,
              'name': affiliate.name,
              'discount_percent': ?affiliate.discountPercent,
            }),
          );
    if (!didWrite) {
      throw StateError('Could not persist the affiliate code.');
    }
  }

  Future<SharedPreferences> get _preferences {
    return _preferencesFuture ??= _loadPreferences();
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
  };

  /// The purchase in [json], or null when this version can't read it, such as
  /// an entitlement or a store from a newer build.
  static Purchase? _purchaseFromJson(Object? json) {
    if (json case {
      'entitlement': final String entitlementId,
      'store': final String storeId,
    }) {
      final entitlement = Entitlement.values
          .where((entitlement) => entitlement.id == entitlementId)
          .firstOrNull;
      final store = PurchaseStore.values
          .where((store) => store.id == storeId)
          .firstOrNull;
      if (entitlement == null || store == null) {
        return null;
      }
      return Purchase(
        entitlement: entitlement,
        store: store,
        purchasedAt: switch (json['purchased_at']) {
          final String date => DateTime.tryParse(date),
          _ => null,
        },
        orderId: switch (json['order_id']) {
          final String orderId => orderId,
          _ => null,
        },
      );
    }
    return null;
  }

  static Affiliate? _affiliateFromJson(Object? json) {
    if (json case {'code': final String code, 'name': final String name}) {
      final discountPercent = switch (json['discount_percent']) {
        final int percent when percent > 0 && percent < 100 => percent,
        _ => null,
      };
      return Affiliate(
        code: code,
        name: name,
        discountPercent: discountPercent,
      );
    }
    return null;
  }
}
