/// Access, purchases, store prices and applied affiliate codes (ADR 0012).
/// `StoreEntitlementRepository` combines the device's store (`PurchaseClient`)
/// with a local copy (`EntitlementStorage`).
library;

export 'src/client/purchase_client.dart';
export 'src/client/purchase_client_exception.dart';
export 'src/client/store_failure.dart';
export 'src/client/store_product.dart';
export 'src/client/store_transaction.dart';
export 'src/entitlement_repository.dart';
export 'src/models/affiliate.dart';
export 'src/models/purchase.dart';
export 'src/models/purchase_offer.dart';
export 'src/models/purchase_outcome.dart';
export 'src/models/store_price.dart';
export 'src/storage/entitlement_storage.dart';
export 'src/storage/shared_preferences_entitlement_storage.dart';
export 'src/store_entitlement_repository.dart';
