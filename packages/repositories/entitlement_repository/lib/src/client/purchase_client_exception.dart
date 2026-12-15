import 'store_failure.dart';

/// A call to the store failed, for [failure].
final class PurchaseClientException implements Exception {
  const PurchaseClientException(this.failure, [this.cause]);

  final StoreFailure failure;

  /// What the store reported, for logs.
  final Object? cause;

  @override
  String toString() => 'PurchaseClientException($failure): $cause';
}
