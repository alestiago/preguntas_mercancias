import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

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

  /// The verified store record for this exact payment, or null if unverified.
  Future<PurchaseDetails?> verifiedPurchase(PurchaseDetails purchase);

  /// The order number the user can quote to the store, if it has one.
  String? orderIdOf(PurchaseDetails purchase);
}
