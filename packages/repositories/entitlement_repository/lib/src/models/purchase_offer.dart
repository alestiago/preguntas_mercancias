import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'store_price.dart';

/// What buying an [Entitlement] costs this user now, on this store.
///
/// Features show it and hand it back to `EntitlementRepository.buy`; only the
/// repository's implementation creates one.
final class PurchaseOffer extends Equatable {
  const PurchaseOffer({
    required this.id,
    required this.entitlement,
    required this.price,
  });

  /// The implementation's reference to the store's product. Opaque to
  /// features.
  final String id;

  final Entitlement entitlement;

  /// What the store will charge, as far as is known before its payment sheet.
  final StorePrice price;

  @override
  List<Object?> get props => [id, entitlement, price];
}
