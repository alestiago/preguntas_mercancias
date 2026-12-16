/// The device's store through Flutter's `in_app_purchase` plugin: the
/// `PurchaseClient` of `entitlement_repository` for the App Store and the Play
/// Store (ADR 0011). Only apps depend on it.
library;

export 'src/in_app_purchase_client.dart' show InAppPurchaseClient;
