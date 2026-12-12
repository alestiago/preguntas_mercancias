import 'package:equatable/equatable.dart';

import 'purchase.dart';
import 'store_price.dart';

/// The device's store (App Store or Play Store), as the purchase repository
/// uses it: a data client (ADR 0011). It knows products and transactions, not
/// entitlements or affiliates.
///
/// Implementations check every purchase before reporting it as
/// [StoreTransactionStatus.purchased], on the device: there is no server.
abstract interface class PurchaseClient {
  /// The store this client talks to. Purchases it reports are paid there.
  PurchaseStore get store;

  /// The products among [productIds] that the store sells, with their
  /// prices. Unknown ids are left out.
  ///
  /// Throws a `PurchaseStoreUnavailableException` when the store can't be
  /// reached.
  Future<List<StoreProduct>> products(Set<String> productIds);

  /// Opens the store's payment sheet for [productId]. How it ends arrives on
  /// [transactions].
  ///
  /// Throws a [PurchaseClientException] when the sheet can't be opened.
  Future<void> buy(String productId);

  /// Every transaction the store reports, from the moment it is listened to:
  /// the outcome of [buy], and purchases that finish outside it (a pending
  /// payment paid later, a purchase left unfinished in an earlier session).
  ///
  /// Single subscription. Listen to it as soon as the client is created.
  Stream<StoreTransaction> get transactions;

  /// What the store account owns now, checked, without refunded purchases.
  ///
  /// Throws a `PurchaseStoreUnavailableException` when the store can't be
  /// reached.
  Future<List<StoreTransaction>> owned();

  /// Tells the store the purchase in [transaction] was delivered, when
  /// [StoreTransaction.needsFinishing]. Until then the App Store delivers it
  /// again on every launch, and the Play Store refunds it after three days.
  Future<void> finish(StoreTransaction transaction);
}

/// A product as the store sells it.
final class StoreProduct extends Equatable {
  const StoreProduct({required this.id, required this.price});

  /// The store's product ID, such as "premium".
  final String id;

  final StorePrice price;

  @override
  List<Object?> get props => [id, price];
}

/// How a transaction stands.
enum StoreTransactionStatus {
  /// Paid and checked: the user owns the product.
  purchased,

  /// Ordered, but paid later. A [purchased] transaction follows once paid.
  pending,

  /// The user closed the payment sheet.
  cancelled,

  /// It didn't happen; [StoreTransaction.failure] says why.
  failed,
}

/// Why a transaction or a call to the store failed.
enum StoreFailure {
  /// The store could not be reached.
  storeUnavailable,

  /// This device or account may not pay, such as parental controls.
  paymentNotAllowed,

  /// The store doesn't sell the product.
  productUnavailable,

  /// The account already owns the product, or a purchase of it is unfinished.
  alreadyOwned,

  /// The purchase failed the check on the device: it may be forged.
  unverified,

  /// Anything else.
  unknown,
}

/// Something the store reports about a purchase.
final class StoreTransaction extends Equatable {
  const StoreTransaction({
    required this.productId,
    required this.status,
    this.failure,
    this.purchasedAt,
    this.orderId,
    this.needsFinishing = false,
    this.handle,
  }) : assert(
         (status == StoreTransactionStatus.failed) == (failure != null),
         'Only a failed transaction has a failure.',
       );

  /// The product, or empty when the store doesn't say (Google Play reports a
  /// cancelled purchase without one).
  final String productId;

  final StoreTransactionStatus status;

  /// Why it failed, when [status] is [StoreTransactionStatus.failed].
  final StoreFailure? failure;

  /// When it was paid, when the store says.
  final DateTime? purchasedAt;

  /// The order number the user can quote to the store, such as Google Play's
  /// "GPA.…", when the store gives one.
  final String? orderId;

  /// Whether `PurchaseClient.finish` must still be called.
  final bool needsFinishing;

  /// The client's own object for the transaction, for [PurchaseClient.finish].
  /// Opaque to the repository.
  final Object? handle;

  @override
  List<Object?> get props => [
    productId,
    status,
    failure,
    purchasedAt,
    orderId,
    needsFinishing,
    handle,
  ];
}

/// A call to the store failed, for [failure].
final class PurchaseClientException implements Exception {
  const PurchaseClientException(this.failure, [this.cause]);

  final StoreFailure failure;

  /// What the store reported, for logs.
  final Object? cause;

  @override
  String toString() => 'PurchaseClientException($failure): $cause';
}
