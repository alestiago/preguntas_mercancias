import 'package:equatable/equatable.dart';

import 'store_failure.dart';

/// Something the store reports about a purchase.
sealed class StoreTransaction extends Equatable {
  const StoreTransaction({this.needsFinishing = false, this.handle});

  /// The product, or null when the store doesn't say (Google Play reports a
  /// cancelled purchase without one).
  String? get productId;

  /// Whether `StoreClient.finishTransaction` must still be called.
  final bool needsFinishing;

  /// The client's own object for `StoreClient.finishTransaction`. Opaque to
  /// the repository.
  final Object? handle;

  @override
  List<Object?> get props => [productId, needsFinishing, handle];
}

/// Paid and checked: the user owns the product.
final class PurchasedStoreTransaction extends StoreTransaction {
  const PurchasedStoreTransaction({
    required this.productId,
    this.purchasedAt,
    this.expiresAt,
    this.orderId,
    this.transactionId,
    super.needsFinishing,
    super.handle,
  });

  @override
  final String productId;

  /// When it was paid, when the store says.
  final DateTime? purchasedAt;

  /// Authoritative end of a verified grant when the store provides one.
  final DateTime? expiresAt;

  /// The order number the user can quote to the store, when available.
  final String? orderId;

  /// A stable store identifier when distinct from the user-facing order.
  final String? transactionId;

  /// What tells this payment apart from another of the same product, when
  /// the store gives anything: [transactionId], else [orderId].
  String? get identity => transactionId ?? orderId;

  @override
  List<Object?> get props => [
    ...super.props,
    purchasedAt,
    expiresAt,
    orderId,
    transactionId,
  ];
}

/// Ordered, but paid later. A [PurchasedStoreTransaction] follows once paid.
final class PendingStoreTransaction extends StoreTransaction {
  const PendingStoreTransaction({required this.productId, super.handle});

  @override
  final String productId;
}

/// The user closed the payment sheet.
final class CancelledStoreTransaction extends StoreTransaction {
  const CancelledStoreTransaction({
    this.productId,
    super.needsFinishing,
    super.handle,
  });

  @override
  final String? productId;
}

/// The transaction failed for [failure].
final class FailedStoreTransaction extends StoreTransaction {
  const FailedStoreTransaction({
    required this.failure,
    this.productId,
    super.needsFinishing,
    super.handle,
  });

  @override
  final String? productId;

  final StoreFailure failure;

  @override
  List<Object?> get props => [...super.props, failure];
}
