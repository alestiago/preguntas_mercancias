import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// Where a purchase was paid.
///
/// [id] is stored user data (the local copy of the purchases keeps it).
/// Never change it after a release.
enum PurchaseStore {
  appStore('app_store'),
  playStore('play_store'),
  web('web');

  const PurchaseStore(this.id);

  final String id;
}

/// Something the user bought.
final class Purchase extends Equatable {
  const Purchase({
    required this.entitlement,
    required this.store,
    this.purchasedAt,
    this.orderId,
  });

  final Entitlement entitlement;

  final PurchaseStore store;

  /// When it was paid, when the store says.
  final DateTime? purchasedAt;

  /// The store's order number, such as Google Play's "GPA.…", when the store
  /// gives one. Shown on the receipt, for the user to quote to the store.
  final String? orderId;

  @override
  List<Object?> get props => [entitlement, store, purchasedAt, orderId];
}
