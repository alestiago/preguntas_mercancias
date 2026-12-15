import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import 'in_app_purchase_connection.dart';

/// StoreKit 2 verifies the records returned by currentEntitlements.
final class AppStoreConnection extends InAppPurchaseConnection {
  AppStoreConnection({
    super.inAppPurchase,
    Future<List<SK2Transaction>> Function()? currentEntitlements,
  }) : _currentEntitlements = currentEntitlements ?? _loadCurrentEntitlements;

  final Future<List<SK2Transaction>> Function() _currentEntitlements;

  @override
  PurchaseStore get store => PurchaseStore.appStore;

  @override
  StoreFailure get cannotPayFailure => StoreFailure.paymentNotAllowed;

  @override
  Future<List<PurchaseDetails>> ownedPurchases() async {
    final transactions = await _currentEntitlements();
    return [for (final transaction in transactions) _details(transaction)];
  }

  @override
  Future<PurchaseDetails?> verifiedPurchase(PurchaseDetails purchase) async {
    final id = purchase.purchaseID;
    if (id == null || id.isEmpty) return null;
    final transactions = await _currentEntitlements();
    for (final transaction in transactions) {
      if (transaction.productId == purchase.productID && transaction.id == id) {
        return _details(transaction);
      }
    }
    return null;
  }

  static SK2PurchaseDetails _details(SK2Transaction transaction) =>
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
      );

  /// StoreKit transaction ids aren't the order numbers shown to the user.
  @override
  String? orderIdOf(PurchaseDetails purchase) => null;

  static Future<List<SK2Transaction>> _loadCurrentEntitlements() {
    if (!InAppPurchaseStoreKitPlatform.isStoreKit2Enabled) {
      throw StateError('StoreKit 2 requires iOS 15 or later.');
    }
    return SK2Transaction.currentEntitlements();
  }
}
