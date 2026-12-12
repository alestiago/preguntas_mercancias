/// What the user may use under the app's rules, what they bought, what buying
/// costs, and the affiliate codes that attribute or discount a purchase
/// (ADR 0011, ADR 0012): the contract, and
/// `StoreEntitlementRepository`, its implementation over the device's store
/// (a `PurchaseClient`) and a local copy (`EntitlementStorage`).
library;

export 'src/affiliate.dart';
export 'src/purchase.dart';
export 'src/purchase_client.dart';
export 'src/purchase_offer.dart';
export 'src/purchase_outcome.dart';
export 'src/entitlement_repository.dart';
export 'src/entitlement_storage.dart';
export 'src/shared_preferences_entitlement_storage.dart';
export 'src/store_price.dart';
export 'src/store_entitlement_repository.dart';
