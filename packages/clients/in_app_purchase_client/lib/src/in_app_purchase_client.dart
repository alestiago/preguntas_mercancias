import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

import 'connections/app_store_connection.dart';
import 'connections/play_store_connection.dart';
import 'connections/store_connection.dart';
import 'google_play_signature.dart';

/// The device's store through Flutter's `in_app_purchase` plugin: the
/// [StoreClient] of the App Store and Play Store builds (ADR 0011).
///
/// Every paid purchase is checked on the device before it is reported as
/// purchased: StoreKit 2's own verification on iOS, the license key's
/// signature on Android. One that fails is reported as
/// [StoreFailure.unverified].
final class InAppPurchaseClient implements StoreClient {
  /// The App Store, through StoreKit 2. Needs iOS 15 or later.
  factory InAppPurchaseClient.appStore() =>
      InAppPurchaseClient(AppStoreConnection());

  /// The Play Store. [licenseKey] is the app's base64 RSA public key, from
  /// Play Console > Monetize with Play > Monetization setup > Licensing.
  ///
  /// Throws a [FormatException] when [licenseKey] isn't one.
  factory InAppPurchaseClient.playStore({required String licenseKey}) =>
      InAppPurchaseClient(PlayStoreConnection(GooglePlaySignature(licenseKey)));

  @visibleForTesting
  InAppPurchaseClient(this._connection);

  final StoreConnection _connection;

  /// The products last queried, because buying needs the plugin's own
  /// object.
  final Map<String, ProductDetails> _productDetails = {};

  @override
  StorePlatform get store => _connection.store;

  @override
  Future<List<StoreProduct>> products(Set<String> productIds) async {
    final ProductDetailsResponse response;
    try {
      response = await _connection.queryProductDetails(productIds);
    } on Object catch (error) {
      throw StoreClientException(StoreFailure.storeUnavailable, error);
    }
    if (response.error case final error? when response.productDetails.isEmpty) {
      throw StoreClientException(StoreFailure.storeUnavailable, error);
    }
    // The plugin lists a Google Play subscription once per offer, such as a
    // prepaid plan and a discount on it. The first one is both shown and
    // bought, so the price on screen is the price charged.
    final firstOffers = <String, ProductDetails>{};
    for (final details in response.productDetails) {
      firstOffers.putIfAbsent(details.id, () => details);
    }
    _productDetails.addAll(firstOffers);
    return [
      for (final details in firstOffers.values)
        StoreProduct(
          id: details.id,
          price: StorePrice(
            formatted: details.price,
            amountMicros: (details.rawPrice * 1000000).round(),
            currencyCode: details.currencyCode,
          ),
        ),
    ];
  }

  @override
  Future<void> startPurchase(String productId) async {
    var details = _productDetails[productId];
    if (details == null) {
      await products({productId});
      details = _productDetails[productId];
      if (details == null) {
        throw const StoreClientException(StoreFailure.productUnavailable);
      }
    }
    if (!await _connection.isAvailable()) {
      throw StoreClientException(_connection.cannotPayFailure);
    }
    final bool started;
    try {
      started = await _connection.buyNonConsumable(
        PurchaseParam(productDetails: details),
      );
    } on PlatformException catch (error) {
      throw StoreClientException(
        // StoreKit refuses while a purchase of the product is unfinished.
        error.code == 'storekit_duplicate_product_object'
            ? StoreFailure.alreadyOwned
            : StoreFailure.unknown,
        error,
      );
    }
    if (!started) {
      // Play Billing says only "not started", for an owned product too.
      throw StoreClientException(
        await _owns(productId)
            ? StoreFailure.alreadyOwned
            : StoreFailure.storeUnavailable,
      );
    }
  }

  @override
  Stream<StoreTransaction> get transactions =>
      _connection.purchaseStream.asyncExpand(
        (purchases) => Stream.fromIterable(purchases).asyncMap(_transactionOf),
      );

  @override
  Future<List<PurchasedStoreTransaction>> fetchOwnedPurchases() async {
    final List<PurchaseDetails> purchases;
    try {
      purchases = await _connection.ownedPurchases();
    } on Object catch (error) {
      throw StoreClientException(StoreFailure.storeUnavailable, error);
    }
    return [for (final purchase in purchases) _purchased(purchase)];
  }

  @override
  Future<void> finishTransaction(StoreTransaction transaction) async {
    if (!transaction.needsFinishing) {
      return;
    }
    final purchase = transaction.handle;
    if (purchase is! PurchaseDetails) {
      throw ArgumentError.value(
        transaction,
        'transaction',
        'Not a transaction from this client.',
      );
    }
    await _connection.completePurchase(purchase);
  }

  Future<StoreTransaction> _transactionOf(PurchaseDetails purchase) async {
    switch (purchase.status) {
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        final PurchaseDetails? verified;
        try {
          verified = await _connection.verifiedPurchase(purchase);
        } on Object {
          // Unchecked counts as unverified. Left unfinished, the App Store
          // delivers it again on the next launch.
          return _unverified(purchase);
        }
        return verified == null
            ? _unverified(purchase)
            : _purchased(verified, original: purchase);
      case PurchaseStatus.pending:
        return PendingStoreTransaction(
          productId: purchase.productID,
          handle: purchase,
        );
      case PurchaseStatus.canceled:
        return CancelledStoreTransaction(
          productId: _productIdOf(purchase),
          needsFinishing: purchase.pendingCompletePurchase,
          handle: purchase,
        );
      case PurchaseStatus.error:
        return FailedStoreTransaction(
          productId: _productIdOf(purchase),
          failure: failureOf(purchase.error),
          needsFinishing: purchase.pendingCompletePurchase,
          handle: purchase,
        );
    }
  }

  PurchasedStoreTransaction _purchased(
    PurchaseDetails purchase, {
    PurchaseDetails? original,
  }) {
    // Fulfill from verified data, finish the plugin event that opened the sheet.
    final handle = original ?? purchase;
    return PurchasedStoreTransaction(
      productId: purchase.productID,
      purchasedAt: _dateOf(purchase.transactionDate),
      orderId: _connection.orderIdOf(purchase),
      transactionId: store == StorePlatform.appStore
          ? purchase.purchaseID
          : null,
      needsFinishing: handle.pendingCompletePurchase,
      handle: handle,
    );
  }

  static FailedStoreTransaction _unverified(PurchaseDetails purchase) {
    return FailedStoreTransaction(
      productId: _productIdOf(purchase),
      failure: StoreFailure.unverified,
      handle: purchase,
    );
  }

  Future<bool> _owns(String productId) async {
    try {
      final purchases = await _connection.ownedPurchases();
      return purchases.any((purchase) => purchase.productID == productId);
    } on Object {
      return false;
    }
  }

  /// The failure an [error] from the plugin stands for. Play Billing reports
  /// its response code as the message, such as
  /// "BillingResponse.itemAlreadyOwned".
  @visibleForTesting
  static StoreFailure failureOf(IAPError? error) {
    final text = '${error?.code} ${error?.message}';
    bool mentions(List<String> words) => words.any(text.contains);
    if (mentions(const ['itemAlreadyOwned'])) {
      return StoreFailure.alreadyOwned;
    }
    if (mentions(const [
      'serviceUnavailable',
      'serviceDisconnected',
      'serviceTimeout',
      'billingUnavailable',
      'networkError',
    ])) {
      return StoreFailure.storeUnavailable;
    }
    if (mentions(const ['itemUnavailable', 'developerError'])) {
      return StoreFailure.productUnavailable;
    }
    return StoreFailure.unknown;
  }

  /// The product of [purchase], or null when the store doesn't say: Google
  /// Play reports a cancelled purchase with an empty one.
  static String? _productIdOf(PurchaseDetails purchase) =>
      purchase.productID.isEmpty ? null : purchase.productID;

  /// The plugin gives dates as milliseconds since the epoch, in a string.
  static DateTime? _dateOf(String? milliseconds) {
    final value = int.tryParse(milliseconds ?? '');
    if (value == null || value <= 0) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
  }
}
