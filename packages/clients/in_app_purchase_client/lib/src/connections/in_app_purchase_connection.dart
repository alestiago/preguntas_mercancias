import 'package:in_app_purchase/in_app_purchase.dart';

import 'store_connection.dart';

/// The plugin calls shared by the App Store and Play Store.
abstract class InAppPurchaseConnection implements StoreConnection {
  InAppPurchaseConnection({InAppPurchase? inAppPurchase})
    : _plugin = inAppPurchase;

  final InAppPurchase? _plugin;
  InAppPurchase get plugin => _plugin ?? InAppPurchase.instance;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => plugin.purchaseStream;

  @override
  Future<bool> isAvailable() => plugin.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> productIds) =>
      plugin.queryProductDetails(productIds);

  @override
  Future<bool> buyNonConsumable(PurchaseParam purchaseParam) =>
      plugin.buyNonConsumable(purchaseParam: purchaseParam);

  @override
  Future<void> completePurchase(PurchaseDetails purchase) =>
      plugin.completePurchase(purchase);
}
