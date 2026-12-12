import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesPurchaseStorage', () {
    final purchase = Purchase(
      entitlement: Entitlement.premium,
      store: PurchaseStore.playStore,
      purchasedAt: DateTime.utc(2026, 12, 12, 17, 42),
      orderId: 'GPA.3301-2345-6789-01234',
    );
    const affiliate = Affiliate(
      code: 'PEPE20',
      name: 'Autoescuela Pepe',
      discountPercent: 20,
    );

    late SharedPreferencesPurchaseStorage storage;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storage = SharedPreferencesPurchaseStorage(keyPrefix: 'app');
    });

    test('starts empty', () async {
      expect(await storage.loadPurchases(), isEmpty);
      expect(await storage.loadAffiliate(), isNull);
    });

    test('keeps purchases', () async {
      await storage.savePurchases([purchase]);

      expect(await storage.loadPurchases(), [purchase]);
    });

    test('keeps a purchase without a date or order', () async {
      const bare = Purchase(
        entitlement: Entitlement.premium,
        store: PurchaseStore.appStore,
      );
      await storage.savePurchases([bare]);

      expect(await storage.loadPurchases(), [bare]);
    });

    test('keeps and removes the affiliate', () async {
      await storage.saveAffiliate(affiliate);
      expect(await storage.loadAffiliate(), affiliate);

      await storage.saveAffiliate(null);
      expect(await storage.loadAffiliate(), isNull);
    });

    // The saved format is stored user data: a failure here means an update
    // would lose what users bought.
    test('reads the format releases save', () async {
      SharedPreferences.setMockInitialValues({
        'app.purchases': jsonEncode([
          {
            'entitlement': 'premium',
            'store': 'play_store',
            'purchased_at': '2026-12-12T17:42:00.000Z',
            'order_id': 'GPA.3301-2345-6789-01234',
          },
        ]),
        'app.affiliate': jsonEncode({
          'code': 'PEPE20',
          'name': 'Autoescuela Pepe',
          'discount_percent': 20,
        }),
      });

      expect(await storage.loadPurchases(), [purchase]);
      expect(await storage.loadAffiliate(), affiliate);
    });

    test('leaves out what this version cannot read', () async {
      SharedPreferences.setMockInitialValues({
        'app.purchases': jsonEncode([
          {'entitlement': 'premium', 'store': 'play_store'},
          {'entitlement': 'from_a_newer_build', 'store': 'play_store'},
          {'entitlement': 'premium', 'store': 'from_a_newer_build'},
          'not a purchase',
        ]),
      });

      expect(await storage.loadPurchases(), [
        const Purchase(
          entitlement: Entitlement.premium,
          store: PurchaseStore.playStore,
        ),
      ]);
    });

    test('reads nothing from a broken value', () async {
      SharedPreferences.setMockInitialValues({
        'app.purchases': '[{',
        'app.affiliate': 'null',
      });

      expect(await storage.loadPurchases(), isEmpty);
      expect(await storage.loadAffiliate(), isNull);
    });

    test("keeps each app's purchases apart", () async {
      await storage.savePurchases([purchase]);

      final other = SharedPreferencesPurchaseStorage(keyPrefix: 'other');

      expect(await other.loadPurchases(), isEmpty);
    });
  });
}
