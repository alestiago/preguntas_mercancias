import 'store_failure.dart';

/// A call to the store failed, for [failure]. The only error a `StoreClient`
/// throws.
final class StoreClientException implements Exception {
  const StoreClientException(this.failure, [this.cause]);

  final StoreFailure failure;

  /// What the store reported, for logs.
  final Object? cause;

  @override
  String toString() => 'StoreClientException($failure): $cause';
}
