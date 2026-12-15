import 'package:equatable/equatable.dart';

import 'store_failure.dart';

/// Something the store reports about a purchase.
sealed class StoreTransaction extends Equatable {
  const StoreTransaction({
    required this.productId,
    this.needsFinishing = false,
    this.handle,
  });

  /// The product, or empty when the store doesn't say (Google Play reports a
  /// cancelled purchase without one).
  final String productId;

  /// Whether `PurchaseClient.finishTransaction` must still be called.
  final bool needsFinishing;

  /// The client's own object for `PurchaseClient.finishTransaction`. Opaque to the
  /// repository.
  final Object? handle;

  @override
  List<Object?> get props => [productId, needsFinishing, handle];
}

/// Paid and checked: the user owns the product.
final class PurchasedStoreTransaction extends StoreTransaction {
  const PurchasedStoreTransaction({
    required super.productId,
    this.purchasedAt,
    this.orderId,
    this.transactionId,
    super.needsFinishing,
    super.handle,
  });

  /// When it was paid, when the store says.
  final DateTime? purchasedAt;

  /// The order number the user can quote to the store, when available.
  final String? orderId;

  /// A stable store identifier when distinct from the user-facing order.
  final String? transactionId;

  @override
  List<Object?> get props => [
    ...super.props,
    purchasedAt,
    orderId,
    transactionId,
  ];
}

/// Ordered, but paid later. A [PurchasedStoreTransaction] follows once paid.
final class PendingStoreTransaction extends StoreTransaction {
  const PendingStoreTransaction({required super.productId, super.handle});
}

/// The user closed the payment sheet.
final class CancelledStoreTransaction extends StoreTransaction {
  const CancelledStoreTransaction({
    required super.productId,
    super.needsFinishing,
    super.handle,
  });
}

/// The transaction failed for [failure].
final class FailedStoreTransaction extends StoreTransaction {
  const FailedStoreTransaction({
    required super.productId,
    required this.failure,
    super.needsFinishing,
    super.handle,
  });

  final StoreFailure failure;

  @override
  List<Object?> get props => [...super.props, failure];
}
