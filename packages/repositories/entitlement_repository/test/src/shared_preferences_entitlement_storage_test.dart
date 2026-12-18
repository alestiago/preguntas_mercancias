import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesEntitlementStorage', () {
    final purchase = Purchase(
      entitlement: Entitlement.premium,
      store: StorePlatform.playStore,
      purchasedAt: DateTime.utc(2026, 12, 12, 17, 42),
      orderId: 'GPA.3301-2345-6789-01234',
    );

    late SharedPreferencesEntitlementStorage storage;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storage = SharedPreferencesEntitlementStorage(keyPrefix: 'app');
    });

    test(
      'web grants are isolated by user and bank without resetting device uses',
      () async {
        SharedPreferencesEntitlementStorage web(String uid, String bank) =>
            SharedPreferencesEntitlementStorage(
              keyPrefix: 'app',
              webAccount: (userId: uid, bankId: bank),
            );
        final owner = web('ana', 'bank');
        await owner.savePurchases([purchase]);
        final date = DateTime.utc(2026, 1, 1);
        await owner.recordFeatureUse(Feature.officialExam, date);
        expect(await web('ana', 'bank').loadPurchases(), [purchase]);
        for (final other in [
          storage,
          web('other', 'bank'),
          web('ana', 'different'),
        ]) {
          expect(await other.loadPurchases(), isEmpty);
          expect((await other.loadFeatureUses())[Feature.officialExam], [date]);
        }
      },
    );

    test('retries opening preferences after a transient failure', () async {
      var calls = 0;
      final retrying = SharedPreferencesEntitlementStorage(
        keyPrefix: 'test',
        loadPreferences: () async {
          if (++calls == 1) throw StateError('unavailable');
          return SharedPreferences.getInstance();
        },
      );
      await expectLater(retrying.loadPurchases(), throwsStateError);
      await retrying.savePurchases([purchase]);
      expect(await retrying.loadPurchases(), [purchase]);
      expect(calls, 2);
    });

    test('starts empty', () async {
      expect(await storage.loadPurchases(), isEmpty);
      expect(await storage.loadFeatureUses(), isEmpty);
      expect(await storage.loadOverride(), isNull);
    });

    test('keeps purchases', () async {
      await storage.savePurchases([purchase]);

      expect(await storage.loadPurchases(), [purchase]);
    });

    test('keeps when a purchase ends', () async {
      final ending = Purchase(
        transactionId: 'storekit-42',
        entitlement: Entitlement.premium,
        store: StorePlatform.appStore,
        purchasedAt: DateTime.utc(2026, 12, 12, 17, 42),
        endsAt: DateTime.utc(2027, 12, 12, 17, 42),
      );
      await storage.savePurchases([ending]);

      expect(await storage.loadPurchases(), [ending]);
      final saved = jsonDecode(
        (await SharedPreferences.getInstance()).getString('app.purchases')!,
      );
      expect(
        (saved as List).single,
        containsPair('transaction_id', 'storekit-42'),
      );
      expect(saved.single, containsPair('ends_at', '2027-12-12T17:42:00.000Z'));
    });

    test('keeps a purchase without a date or order', () async {
      const bare = Purchase(
        entitlement: Entitlement.premium,
        store: StorePlatform.appStore,
      );
      await storage.savePurchases([bare]);

      expect(await storage.loadPurchases(), [bare]);
    });

    test('adds uses to those saved', () async {
      final first = DateTime.utc(2026, 12, 12, 9);
      final second = DateTime.utc(2026, 12, 13, 9);

      await storage.recordFeatureUse(Feature.officialExam, first);
      await storage.recordFeatureUse(Feature.officialExam, second);
      await storage.recordFeatureUse(Feature.fullSearch, second);

      expect(await storage.loadFeatureUses(), {
        Feature.officialExam: [first, second],
        Feature.fullSearch: [second],
      });
    });

    test('keeps and removes the override', () async {
      await storage.saveOverride({Entitlement.premium});
      expect(await storage.loadOverride(), {Entitlement.premium});

      await storage.saveOverride(const {});
      expect(await storage.loadOverride(), isEmpty);

      await storage.saveOverride(null);
      expect(await storage.loadOverride(), isNull);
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
        'app.feature_uses': jsonEncode({
          'official_exam': ['2026-12-12T09:00:00.000Z'],
        }),
        // Saved by SettingsRepository before the override moved here.
        'app.developer_entitlement_override': ['premium'],
      });

      expect(await storage.loadPurchases(), [purchase]);
      expect(await storage.loadFeatureUses(), {
        Feature.officialExam: [DateTime.utc(2026, 12, 12, 9)],
      });
      expect(await storage.loadOverride(), {Entitlement.premium});
    });

    test('saves uses in the format releases read', () async {
      await storage.recordFeatureUse(
        Feature.officialExam,
        DateTime.utc(2026, 12, 12, 9),
      );

      final preferences = await SharedPreferences.getInstance();
      expect(jsonDecode(preferences.getString('app.feature_uses')!), {
        'official_exam': ['2026-12-12T09:00:00.000Z'],
      });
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
          store: StorePlatform.playStore,
        ),
      ]);
    });

    test('keeps the uses of features from a newer build', () async {
      SharedPreferences.setMockInitialValues({
        'app.feature_uses': jsonEncode({
          'from_a_newer_build': ['2026-12-01T09:00:00.000Z'],
          'official_exam': ['2026-12-01T09:00:00.000Z', 'not a date', 3],
        }),
        'app.developer_entitlement_override': ['from_a_newer_build'],
      });

      expect(await storage.loadFeatureUses(), {
        Feature.officialExam: [DateTime.utc(2026, 12, 1, 9)],
      });
      expect(await storage.loadOverride(), isEmpty);

      await storage.recordFeatureUse(
        Feature.officialExam,
        DateTime.utc(2026, 12, 12, 9),
      );

      final preferences = await SharedPreferences.getInstance();
      expect(
        (jsonDecode(preferences.getString('app.feature_uses')!) as Map).keys,
        contains('from_a_newer_build'),
      );
    });

    test('reads nothing from a broken value', () async {
      SharedPreferences.setMockInitialValues({
        'app.purchases': '[{',
        'app.feature_uses': '{',
      });

      expect(await storage.loadPurchases(), isEmpty);
      expect(await storage.loadFeatureUses(), isEmpty);
    });

    test("keeps each app's purchases apart", () async {
      await storage.savePurchases([purchase]);

      final other = SharedPreferencesEntitlementStorage(keyPrefix: 'other');

      expect(await other.loadPurchases(), isEmpty);
    });
  });
}
