import 'store_client.dart';

/// One recipient account and bank for the lifetime of the client.
/// Implementations check that the cookie still belongs to this user.
abstract interface class WebStoreClient implements StoreClient {
  String get userId;
  String get bankId;

  Future<String> startRecovery(String email);

  /// Returns true if overlapping grants require manual review.
  Future<bool> confirmRecovery({
    required String requestId,
    required String code,
    required bool confirm,
  });

  /// The client also requests fresh proof for the destination account.
  Future<bool> transferPurchase({
    required String purchaseId,
    required String sourceToken,
    required bool consent,
  });
}

enum OwnershipOutcome { applied, requiresReview, refreshPending }

enum OwnershipFailure {
  invalid,
  unauthenticated,
  throttled,
  unavailable,
  cancelled,
}

final class OwnershipException implements Exception {
  const OwnershipException(this.failure);
  final OwnershipFailure failure;
  @override
  String toString() => 'OwnershipException($failure)';
}
