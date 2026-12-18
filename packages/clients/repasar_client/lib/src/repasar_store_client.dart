import 'dart:async';

import 'package:connectrpc/connect.dart' as rpc;
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:intl/intl.dart';
import 'package:repasar_api_client/repasar_api_client.dart' as api;
import 'package:uuid/uuid.dart';

import 'connect.dart';

/// [WebStoreClient] over the Billing and Entitlements services. Checkout is
/// pending until a subsequent server sync returns a paid grant. The shell
/// supplies browser navigation.
final class RepasarStoreClient implements WebStoreClient {
  RepasarStoreClient({
    required rpc.Transport transport,
    required this.userId,
    required this.bankId,
    required this._launchCheckout,
  }) : _billing = api.BillingServiceClient(transport),
       _sessions = api.SessionsServiceClient(transport),
       _entitlements = api.EntitlementsServiceClient(transport) {
    if (userId.isEmpty || bankId.isEmpty) {
      throw ArgumentError('An account and bank are required.');
    }
  }

  @override
  final String userId;
  @override
  final String bankId;
  final Future<void> Function(Uri url) _launchCheckout;
  final api.BillingServiceClient _billing;
  final api.SessionsServiceClient _sessions;
  final api.EntitlementsServiceClient _entitlements;
  final _events = StreamController<StoreTransaction>();
  final _attempts = <String, String>{};

  @override
  StorePlatform get store => StorePlatform.web;
  @override
  Stream<StoreTransaction> get transactions => _events.stream;

  Future<String> _checkAccount() => currentHandle(_sessions, userId);

  @override
  Future<List<StoreProduct>> products(Set<String> productIds) =>
      _storeCall(() async {
        final products = <StoreProduct>[];
        for (final id in productIds) {
          api.GetOfferResponse offer;
          try {
            offer = await _billing.getOffer(
              api.GetOfferRequest(bankId: bankId, productId: id),
            );
          } on rpc.ConnectException catch (error) {
            if (error.code == rpc.Code.notFound) continue;
            rethrow;
          }
          if (offer.bankId != bankId ||
              offer.productId != id ||
              offer.currency != 'EUR' ||
              offer.amountMinor <= 0) {
            throw const StoreClientException(StoreFailure.productUnavailable);
          }
          final price = NumberFormat.simpleCurrency(
            locale: 'es_ES',
            name: offer.currency,
          );
          products.add(
            StoreProduct(
              id: id,
              price: StorePrice(
                formatted: price.format(offer.amountMinor / 100),
                amountMicros: offer.amountMinor * 10000,
                currencyCode: offer.currency,
              ),
            ),
          );
        }
        return products;
      });

  @override
  Future<void> startPurchase(String productId) => _storeCall(() async {
    final handle = await _checkAccount();
    // An ambiguous network failure may have created an order. Retry the
    // same UUID until the checkout has opened or the order is terminal.
    final requestId = _attempts.putIfAbsent(productId, () => const Uuid().v4());
    try {
      final checkout = await _billing.createCheckout(
        api.CreateCheckoutRequest(
          requestId: requestId,
          bankId: bankId,
          productId: productId,
        ),
      );
      final url = Uri.tryParse(checkout.checkoutUrl);
      if (await _checkAccount() != handle ||
          checkout.orderId.isEmpty ||
          url == null ||
          url.scheme != 'https' ||
          url.host.isEmpty ||
          url.userInfo.isNotEmpty) {
        throw const StoreClientException(StoreFailure.unverified);
      }
      await _launchCheckout(url);
      _attempts.remove(productId);
      _events.add(PendingStoreTransaction(productId: productId));
    } on rpc.ConnectException catch (error) {
      if (error.code == rpc.Code.failedPrecondition ||
          error.code == rpc.Code.alreadyExists) {
        _attempts.remove(productId);
      }
      rethrow;
    }
  });

  @override
  Future<List<PurchasedStoreTransaction>> fetchOwnedPurchases() => _storeCall(
    () async {
      final handle = await _checkAccount();
      final result = await _entitlements.getEntitlements(
        api.GetEntitlementsRequest(bankId: bankId),
      );
      if (result.bankId != bankId || await _checkAccount() != handle) {
        throw const StoreClientException(StoreFailure.unverified);
      }
      return result.grants
          .map((grant) {
            final paid = grant.paidAtMs.toInt();
            final end = grant.expiresAtMs.toInt();
            if (grant.purchaseId.isEmpty ||
                grant.productId.isEmpty ||
                paid <= 0 ||
                paid >= end) {
              throw const StoreClientException(StoreFailure.unverified);
            }
            return PurchasedStoreTransaction(
              productId: grant.productId,
              transactionId: grant.purchaseId,
              purchasedAt: DateTime.fromMillisecondsSinceEpoch(
                paid,
                isUtc: true,
              ),
              expiresAt: DateTime.fromMillisecondsSinceEpoch(end, isUtc: true),
            );
          })
          .toList(growable: false);
    },
  );

  @override
  Future<void> finishTransaction(StoreTransaction transaction) async {
    // Stripe delivery is acknowledged by the webhook on the server.
  }

  static Future<T> _storeCall<T>(Future<T> Function() call) =>
      translateErrors<T, StoreClientException>(
        call,
        (code) => StoreClientException(switch (code) {
          rpc.Code.alreadyExists => StoreFailure.alreadyOwned,
          rpc.Code.notFound => StoreFailure.productUnavailable,
          rpc.Code.permissionDenied ||
          rpc.Code.unauthenticated => StoreFailure.paymentNotAllowed,
          _ => StoreFailure.storeUnavailable,
        }),
      );
}
