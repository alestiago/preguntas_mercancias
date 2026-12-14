import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_client/src/in_app_purchase_client.dart';
import 'package:in_app_purchase_client/src/store_connection.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

void main() {
  group('InAppPurchaseClient', () {
    late _FakeStoreConnection connection;
    late InAppPurchaseClient client;

    setUp(() {
      connection = _FakeStoreConnection();
      client = InAppPurchaseClient(connection);
    });

    test('is the connection\'s store', () {
      expect(client.store, PurchaseStore.playStore);
    });

    group('products', () {
      test("are the store's, with exact micros", () async {
        connection.productDetails = [premiumDetails, premiumDetails];

        expect(await client.products({'premium'}), [
          const StoreProduct(
            id: 'premium',
            price: StorePrice(
              formatted: '9,99 €',
              amountMicros: 9990000,
              currencyCode: 'EUR',
            ),
          ),
        ]);
        expect(connection.queriedProductIds, [
          {'premium'},
        ]);
      });

      test('are empty for products the store does not sell', () async {
        connection.productDetails = [];

        expect(await client.products({'premium'}), isEmpty);
      });

      test('throw when the store reports an error and nothing else', () {
        connection.productError = IAPError(
          source: 'google_play',
          code: 'product_query_error',
          message: 'BillingResponse.serviceUnavailable',
        );

        expect(
          client.products({'premium'}),
          throwsA(isA<PurchaseStoreUnavailableException>()),
        );
      });

      test('throw when the plugin throws', () {
        connection.productException = PlatformException(code: 'offline');

        expect(
          client.products({'premium'}),
          throwsA(isA<PurchaseStoreUnavailableException>()),
        );
      });
    });

    group('buy', () {
      test('buys the offer whose price it showed', () async {
        final discount = ProductDetails(
          id: 'premium',
          title: 'Premium',
          description: 'Un año',
          price: '7,99 €',
          rawPrice: 7.99,
          currencyCode: 'EUR',
        );
        connection.productDetails = [premiumDetails, discount];

        final shown = await client.products({'premium'});
        await client.buy('premium');

        expect(shown.single.price.formatted, '9,99 €');
        expect(connection.boughtProducts, [premiumDetails]);
      });

      test('opens the sheet for the product', () async {
        await client.buy('premium');

        expect(connection.boughtProducts, [premiumDetails]);
      });

      test('reuses the product already queried', () async {
        await client.products({'premium'});
        await client.buy('premium');

        expect(connection.queriedProductIds, hasLength(1));
      });

      test('fails for a product the store does not sell', () {
        connection.productDetails = [];

        expect(
          client.buy('premium'),
          throwsA(_failure(StoreFailure.productUnavailable)),
        );
      });

      test('fails when the products cannot be loaded', () {
        connection.productException = PlatformException(code: 'offline');

        expect(
          client.buy('premium'),
          throwsA(_failure(StoreFailure.storeUnavailable)),
        );
      });

      test("fails with the store's reason when it can't pay", () {
        connection.available = false;
        connection.cannotPayFailure = StoreFailure.paymentNotAllowed;

        expect(
          client.buy('premium'),
          throwsA(_failure(StoreFailure.paymentNotAllowed)),
        );
      });

      test('is already owned while StoreKit has it unfinished', () {
        connection.buyException = PlatformException(
          code: 'storekit_duplicate_product_object',
        );

        expect(
          client.buy('premium'),
          throwsA(_failure(StoreFailure.alreadyOwned)),
        );
      });

      test('fails for any other error the plugin throws', () {
        connection.buyException = PlatformException(code: 'storekit2_error');

        expect(client.buy('premium'), throwsA(_failure(StoreFailure.unknown)));
      });

      test('is already owned when the sheet does not open for one', () {
        connection.started = false;
        connection.owned = [_purchase(PurchaseStatus.restored)];

        expect(
          client.buy('premium'),
          throwsA(_failure(StoreFailure.alreadyOwned)),
        );
      });

      test('fails when the sheet does not open otherwise', () {
        connection.started = false;

        expect(
          client.buy('premium'),
          throwsA(_failure(StoreFailure.storeUnavailable)),
        );
      });
    });

    group('transactions', () {
      Future<StoreTransaction> report(PurchaseDetails purchase) {
        final transaction = client.transactions.first;
        connection.purchases.add([purchase]);
        return transaction;
      }

      test('report a checked purchase', () async {
        final purchase = _purchase(PurchaseStatus.purchased)
          ..pendingCompletePurchase = true;

        expect(
          await report(purchase),
          StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.purchased,
            purchasedAt: DateTime.utc(2026, 12, 12, 17, 42),
            orderId: 'GPA.3301-2345-6789-01234',
            needsFinishing: true,
            handle: purchase,
          ),
        );
      });

      test('report a purchase that fails the check as unverified', () async {
        connection.genuine = false;
        final purchase = _purchase(PurchaseStatus.purchased)
          ..pendingCompletePurchase = true;

        final transaction = await report(purchase);

        expect(transaction.status, StoreTransactionStatus.failed);
        expect(transaction.failure, StoreFailure.unverified);
        expect(transaction.needsFinishing, isFalse);
      });

      test('report a purchase that cannot be checked as unverified', () async {
        connection.genuineError = PlatformException(code: 'storekit_error');

        final transaction = await report(_purchase(PurchaseStatus.purchased));

        expect(transaction.failure, StoreFailure.unverified);
      });

      test('report a pending payment', () async {
        final transaction = await report(_purchase(PurchaseStatus.pending));

        expect(transaction.status, StoreTransactionStatus.pending);
        expect(transaction.productId, 'premium');
      });

      test('report a cancellation without a product, as Play does', () async {
        final transaction = await report(
          _purchase(PurchaseStatus.canceled, productId: ''),
        );

        expect(transaction.status, StoreTransactionStatus.cancelled);
        expect(transaction.productId, isEmpty);
      });

      test("report an error with Play's reason", () async {
        final purchase = _purchase(PurchaseStatus.error)
          ..error = IAPError(
            source: 'google_play',
            code: 'purchase_error',
            message: 'BillingResponse.itemAlreadyOwned',
          );

        final transaction = await report(purchase);

        expect(transaction.status, StoreTransactionStatus.failed);
        expect(transaction.failure, StoreFailure.alreadyOwned);
      });

      test('keep the order of a batch', () async {
        final transactions = client.transactions.take(2).toList();
        connection.purchases.add([
          _purchase(PurchaseStatus.pending),
          _purchase(PurchaseStatus.purchased),
        ]);

        expect((await transactions).map((transaction) => transaction.status), [
          StoreTransactionStatus.pending,
          StoreTransactionStatus.purchased,
        ]);
      });
    });

    group('owned', () {
      test('is what the account owns', () async {
        final purchase = _purchase(PurchaseStatus.restored);
        connection.owned = [purchase];

        expect(await client.owned(), [
          StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.purchased,
            purchasedAt: DateTime.utc(2026, 12, 12, 17, 42),
            orderId: 'GPA.3301-2345-6789-01234',
            handle: purchase,
          ),
        ]);
      });

      test('throws when the store cannot be reached', () {
        connection.ownedError = IAPError(
          source: 'google_play',
          code: 'restore_transactions_failed',
          message: 'BillingResponse.serviceDisconnected',
        );

        expect(
          client.owned(),
          throwsA(isA<PurchaseStoreUnavailableException>()),
        );
      });
    });

    group('finish', () {
      test('completes a purchase that needs it', () async {
        final purchase = _purchase(PurchaseStatus.purchased);

        await client.finish(
          StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.purchased,
            needsFinishing: true,
            handle: purchase,
          ),
        );

        expect(connection.completed, [purchase]);
      });

      test('does nothing for one that does not', () async {
        await client.finish(
          StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.purchased,
            handle: _purchase(PurchaseStatus.purchased),
          ),
        );

        expect(connection.completed, isEmpty);
      });

      test('refuses a transaction from another client', () {
        expect(
          client.finish(
            const StoreTransaction(
              productId: 'premium',
              status: StoreTransactionStatus.purchased,
              needsFinishing: true,
            ),
          ),
          throwsArgumentError,
        );
      });
    });

    test('maps Play Billing responses to failures', () {
      StoreFailure failureFor(String response) => InAppPurchaseClient.failureOf(
        IAPError(
          source: 'google_play',
          code: 'purchase_error',
          message: response,
        ),
      );

      expect(
        failureFor('BillingResponse.itemAlreadyOwned'),
        StoreFailure.alreadyOwned,
      );
      expect(
        failureFor('BillingResponse.serviceUnavailable'),
        StoreFailure.storeUnavailable,
      );
      expect(
        failureFor('BillingResponse.billingUnavailable'),
        StoreFailure.storeUnavailable,
      );
      expect(
        failureFor('BillingResponse.networkError'),
        StoreFailure.storeUnavailable,
      );
      expect(
        failureFor('BillingResponse.itemUnavailable'),
        StoreFailure.productUnavailable,
      );
      expect(failureFor('BillingResponse.error'), StoreFailure.unknown);
      expect(InAppPurchaseClient.failureOf(null), StoreFailure.unknown);
    });
  });
}

final premiumDetails = ProductDetails(
  id: 'premium',
  title: 'Premium',
  description: 'Todo, un año',
  price: '9,99 €',
  rawPrice: 9.99,
  currencyCode: 'EUR',
);

PurchaseDetails _purchase(
  PurchaseStatus status, {
  String productId = 'premium',
}) {
  return PurchaseDetails(
    purchaseID: 'GPA.3301-2345-6789-01234',
    productID: productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: '{}',
      serverVerificationData: 'token',
      source: 'google_play',
    ),
    transactionDate:
        '${DateTime.utc(2026, 12, 12, 17, 42).millisecondsSinceEpoch}',
    status: status,
  );
}

Matcher _failure(StoreFailure failure) => isA<PurchaseClientException>().having(
  (exception) => exception.failure,
  'failure',
  failure,
);

final class _FakeStoreConnection implements StoreConnection {
  @override
  PurchaseStore get store => PurchaseStore.playStore;

  @override
  StoreFailure cannotPayFailure = StoreFailure.storeUnavailable;

  final purchases = StreamController<List<PurchaseDetails>>.broadcast();
  bool available = true;
  List<ProductDetails> productDetails = [premiumDetails];
  IAPError? productError;
  Object? productException;
  bool started = true;
  Object? buyException;
  List<PurchaseDetails> owned = [];
  Object? ownedError;
  bool genuine = true;
  Object? genuineError;

  final List<Set<String>> queriedProductIds = [];
  final List<ProductDetails> boughtProducts = [];
  final List<PurchaseDetails> completed = [];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => purchases.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> productIds,
  ) async {
    queriedProductIds.add(productIds);
    if (productException case final exception?) {
      throw exception;
    }
    return ProductDetailsResponse(
      productDetails: productError == null ? productDetails : const [],
      notFoundIDs: const [],
      error: productError,
    );
  }

  @override
  Future<bool> buyNonConsumable(PurchaseParam purchaseParam) async {
    boughtProducts.add(purchaseParam.productDetails);
    if (buyException case final exception?) {
      throw exception;
    }
    return started;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed.add(purchase);
  }

  @override
  Future<List<PurchaseDetails>> ownedPurchases() async {
    if (ownedError case final error?) {
      throw error;
    }
    return owned;
  }

  @override
  Future<bool> isGenuine(PurchaseDetails purchase) async {
    if (genuineError case final error?) {
      throw error;
    }
    return genuine;
  }

  @override
  String? orderIdOf(PurchaseDetails purchase) => purchase.purchaseID;
}
