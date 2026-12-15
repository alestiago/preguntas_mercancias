import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/development.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const price = StorePrice(
    formatted: '9,99 €',
    amountMicros: 9990000,
    currencyCode: 'EUR',
  );
  final paidAt = DateTime.utc(2026, 12, 14, 10);

  DemoPurchaseClient demo() => DemoPurchaseClient(
    store: PurchaseStore.playStore,
    price: price,
    now: () => paidAt,
  );

  test('sells every product it is asked about, at its price', () async {
    expect(await demo().products({'premium'}), [
      const StoreProduct(id: 'premium', price: price),
    ]);
  });

  test('reports a purchase after buy, dated then', () async {
    final client = demo();
    final reported = client.transactions.first;

    await client.startPurchase('premium');

    expect(
      await reported,
      PurchasedStoreTransaction(
        productId: 'premium',
        purchasedAt: paidAt,
        orderId: 'DEMO-1',
      ),
    );
  });

  test('never syncs, as if offline', () {
    expect(
      demo().fetchOwnedPurchases(),
      throwsA(isA<PurchaseStoreUnavailableException>()),
    );
  });

  test('a demo purchase lasts in the repository like a real one', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = StoreEntitlementRepository(
      storage: SharedPreferencesEntitlementStorage(keyPrefix: 'demo'),
      loadAffiliates: () async => const [],
      client: demo(),
      policy: const FeaturePolicy(
        durations: {Entitlement.premium: Duration(days: 365)},
      ),
      now: () => paidAt,
    );
    addTearDown(repository.close);

    final offer = (await repository.offerFor(Entitlement.premium))!;
    final outcome = await repository.buy(offer);

    expect(
      outcome,
      isA<CompletedPurchaseOutcome>().having(
        (outcome) => outcome.purchase.endsAt,
        'endsAt',
        paidAt.add(const Duration(days: 365)),
      ),
    );
    expect((await repository.watchAccess().first).owned, {Entitlement.premium});
  });
}
