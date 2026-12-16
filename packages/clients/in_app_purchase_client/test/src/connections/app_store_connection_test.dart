import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_client/src/connections/app_store_connection.dart';
import 'package:in_app_purchase_client/src/in_app_purchase_client.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

void main() {
  SK2Transaction record(String id, String product, String date) =>
      SK2Transaction(
        id: id,
        originalId: id,
        productId: product,
        purchaseDate: date,
        appAccountToken: null,
      );
  final records = [
    record('11', 'premium', '1000'),
    record('22', 'other', '2000'),
    record('33', 'premium', '3000'),
  ];

  PurchaseDetails event(String? id) => PurchaseDetails(
    productID: 'premium',
    purchaseID: id,
    transactionDate: '9999',
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: '',
      source: 'app_store',
    ),
    status: PurchaseStatus.purchased,
  )..pendingCompletePurchase = true;

  test('matches both identifiers and takes the verified date', () async {
    final connection = AppStoreConnection(
      currentEntitlements: () async => records,
    );
    for (final id in [null, '', '22', '44']) {
      expect(await connection.verifiedPurchase(event(id)), isNull);
    }
    final verified = await connection.verifiedPurchase(event('33'));
    expect(verified?.transactionDate, '3000');
    expect(verified?.purchaseID, '33');
    expect(connection.orderIdOf(verified!), isNull);
  });

  test(
    'restoring keeps the transaction id separate from the order number',
    () async {
      final client = InAppPurchaseClient(
        AppStoreConnection(currentEntitlements: () async => [records.last]),
      );
      final owned = (await client.fetchOwnedPurchases()).single;
      expect(owned, isA<PurchasedStoreTransaction>());
      expect(owned.transactionId, '33');
      expect(owned.orderId, isNull);
      expect(
        owned.purchasedAt,
        DateTime.fromMillisecondsSinceEpoch(3000, isUtc: true),
      );
    },
  );
}
