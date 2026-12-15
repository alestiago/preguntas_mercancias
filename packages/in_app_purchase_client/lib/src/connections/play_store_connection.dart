import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart'
    show GooglePlayPurchaseDetails, InAppPurchaseAndroidPlatformAddition;

import '../google_play_signature.dart';
import 'in_app_purchase_connection.dart';

/// The Play Store, through Play Billing.
final class PlayStoreConnection extends InAppPurchaseConnection {
  PlayStoreConnection(this._signature, {super.inAppPurchase});

  final GooglePlaySignature _signature;

  @override
  PurchaseStore get store => PurchaseStore.playStore;

  @override
  StoreFailure get cannotPayFailure => StoreFailure.storeUnavailable;

  @override
  Future<List<PurchaseDetails>> ownedPurchases() async {
    final response = await plugin
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (response.error case final error?) {
      throw error;
    }
    return [
      for (final purchase in response.pastPurchases)
        if (purchase.status == PurchaseStatus.purchased && _isGenuine(purchase))
          purchase,
    ];
  }

  @override
  Future<PurchaseDetails?> verifiedPurchase(PurchaseDetails purchase) async =>
      _isGenuine(purchase) ? purchase : null;

  bool _isGenuine(PurchaseDetails purchase) {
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
