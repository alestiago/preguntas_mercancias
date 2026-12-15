import '../models/purchase.dart';
import 'purchase_client_exception.dart';
import 'store_product.dart';
import 'store_transaction.dart';

/// The device's store (App Store or Play Store), as the entitlement repository
/// uses it: a data client (ADR 0011). It knows products and transactions, not
/// entitlements or affiliates.
///
/// Implementations verify purchases on the device before reporting a
/// [PurchasedStoreTransaction].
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
  Future<void> startPurchase(String productId);

  /// Every transaction the store reports, from the moment it is listened to:
  /// the outcome of [startPurchase], and purchases that finish outside it (a pending
  /// payment paid later, a purchase left unfinished in an earlier session).
  ///
  /// Single subscription. Listen to it as soon as the client is created.
  Stream<StoreTransaction> get transactions;

  /// What the store account owns now, checked, without refunded purchases.
  ///
  /// Throws a `PurchaseStoreUnavailableException` when the store can't be
  /// reached.
  Future<List<PurchasedStoreTransaction>> fetchOwnedPurchases();

  /// Tells the store the purchase in [transaction] was delivered, when
  /// [StoreTransaction.needsFinishing]. Until then the App Store delivers it
  /// again on every launch, and the Play Store refunds it after three days.
  Future<void> finishTransaction(StoreTransaction transaction);
}
