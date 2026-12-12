import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart'
    hide kIAPSource;
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

import 'google_play_signature.dart';

/// What `InAppPurchaseClient` needs from one store's plugin: the shared
/// `in_app_purchase` calls, and what each store does its own way (what the
/// account owns, and the check on the device).
///
/// Thin on purpose: the rules are in `InAppPurchaseClient`, which tests drive
/// through a fake connection.
abstract interface class StoreConnection {
  PurchaseStore get store;

  /// Why [buyNonConsumable] can't start when [isAvailable] is false.
  StoreFailure get cannotPayFailure;

  Stream<List<PurchaseDetails>> get purchaseStream;

  Future<bool> isAvailable();

  Future<ProductDetailsResponse> queryProductDetails(Set<String> productIds);

  /// Whether the store's sheet opened.
  Future<bool> buyNonConsumable(PurchaseParam purchaseParam);

  Future<void> completePurchase(PurchaseDetails purchase);

  /// The paid purchases the account owns now, already checked, without
  /// refunded ones. Throws when the store can't be reached.
  Future<List<PurchaseDetails>> ownedPurchases();

  /// Whether [purchase], reported as paid, passes the check on the device.
  Future<bool> isGenuine(PurchaseDetails purchase);

  /// The order number the user can quote to the store, if it has one.
  String? orderIdOf(PurchaseDetails purchase);
}

/// The App Store, through StoreKit 2 (the plugin's default from iOS 15).
///
/// StoreKit 2 checks every transaction's signature itself. The plugin reports
/// the purchase sheet's result without that check, so a paid purchase counts
/// only once it is among the account's current entitlements, which hold only
/// checked transactions and leave out refunded ones.
final class AppStoreConnection implements StoreConnection {
  AppStoreConnection({InAppPurchase? inAppPurchase})
    : _inAppPurchase = inAppPurchase ?? InAppPurchase.instance;

  final InAppPurchase _inAppPurchase;

  @override
  PurchaseStore get store => PurchaseStore.appStore;

  /// StoreKit's `canMakePayments` is false under parental controls, for
  /// instance; the store itself may be reachable.
  @override
  StoreFailure get cannotPayFailure => StoreFailure.paymentNotAllowed;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream =>
      _inAppPurchase.purchaseStream;

  @override
  Future<bool> isAvailable() => _inAppPurchase.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> productIds) =>
      _inAppPurchase.queryProductDetails(productIds);

  @override
  Future<bool> buyNonConsumable(PurchaseParam purchaseParam) =>
      _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);

  @override
  Future<void> completePurchase(PurchaseDetails purchase) =>
      _inAppPurchase.completePurchase(purchase);

  @override
  Future<List<PurchaseDetails>> ownedPurchases() async {
    _checkStoreKit2();
    final transactions = await SK2Transaction.currentEntitlements();
    return [
      for (final transaction in transactions)
        SK2PurchaseDetails(
          productID: transaction.productId,
          purchaseID: transaction.id,
          verificationData: PurchaseVerificationData(
            localVerificationData: transaction.jsonRepresentation ?? '',
            serverVerificationData: transaction.receiptData ?? '',
            source: kIAPSource,
          ),
          transactionDate: transaction.purchaseDate,
          status: PurchaseStatus.restored,
          sk2Transaction: transaction,
        ),
    ];
  }

  @override
  Future<bool> isGenuine(PurchaseDetails purchase) async {
    _checkStoreKit2();
    final transactions = await SK2Transaction.currentEntitlements();
    return transactions.any(
      (transaction) => transaction.productId == purchase.productID,
    );
  }

  /// StoreKit 2 transaction ids aren't the order ID Apple shows the user.
  @override
  String? orderIdOf(PurchaseDetails purchase) => null;

  static void _checkStoreKit2() {
    if (!InAppPurchaseStoreKitPlatform.isStoreKit2Enabled) {
      throw StateError(
        'StoreKit 1 is not supported: the app needs iOS 15 or later.',
      );
    }
  }
}

/// The Play Store, through Play Billing.
///
/// A paid purchase counts once its signature checks against the app's
/// license key ([GooglePlaySignature]).
final class PlayStoreConnection implements StoreConnection {
  PlayStoreConnection(this._signature, {InAppPurchase? inAppPurchase})
    : _inAppPurchase = inAppPurchase ?? InAppPurchase.instance;

  final GooglePlaySignature _signature;
  final InAppPurchase _inAppPurchase;

  @override
  PurchaseStore get store => PurchaseStore.playStore;

  /// Play Billing isn't available on this device, or not right now.
  @override
  StoreFailure get cannotPayFailure => StoreFailure.storeUnavailable;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream =>
      _inAppPurchase.purchaseStream;

  @override
  Future<bool> isAvailable() => _inAppPurchase.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> productIds) =>
      _inAppPurchase.queryProductDetails(productIds);

  @override
  Future<bool> buyNonConsumable(PurchaseParam purchaseParam) =>
      _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);

  /// Acknowledges the purchase. The facade drops Play's answer; a purchase
  /// left unacknowledged is still unacknowledged at the next sync, which
  /// finishes it again.
  @override
  Future<void> completePurchase(PurchaseDetails purchase) =>
      _inAppPurchase.completePurchase(purchase);

  @override
  Future<List<PurchaseDetails>> ownedPurchases() async {
    final response = await _inAppPurchase
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (response.error case final error?) {
      throw error;
    }
    return [
      for (final purchase in response.pastPurchases)
        if (purchase.status == PurchaseStatus.purchased &&
            await isGenuine(purchase))
          purchase,
    ];
  }

  @override
  Future<bool> isGenuine(PurchaseDetails purchase) async {
    if (purchase is! GooglePlayPurchaseDetails) {
      return false;
    }
    return _signature.verify(
      purchase.billingClientPurchase.originalJson,
      purchase.billingClientPurchase.signature,
    );
  }

  /// Google Play's "GPA.…" order number.
  @override
  String? orderIdOf(PurchaseDetails purchase) {
    final orderId = purchase.purchaseID;
    return orderId == null || orderId.isEmpty ? null : orderId;
  }
}
