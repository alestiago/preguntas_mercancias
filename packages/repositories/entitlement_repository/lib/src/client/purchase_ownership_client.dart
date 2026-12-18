/// Moves a web purchase to the signed-in account: receipt recovery for
/// guests, or a transfer with proof of both accounts. One recipient account
/// for the lifetime of the client.
abstract interface class PurchaseOwnershipClient {
  String get userId;

  /// Returns an opaque request ID that reveals nothing about eligibility.
  Future<String> startRecovery(String email);

  /// Returns true if overlapping grants require manual review.
  Future<bool> confirmRecovery({
    required String requestId,
    required String code,
    required bool confirm,
  });

  /// The client also requests fresh proof for the destination account.
  /// Returns true if overlapping grants require manual review.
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
