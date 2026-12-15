import 'package:equatable/equatable.dart';

import 'purchase.dart';

/// How an attempt to buy ended.
sealed class PurchaseOutcome extends Equatable {
  const PurchaseOutcome();

  @override
  List<Object?> get props => [];
}

/// Paid. The [purchase] is available even if local persistence must retry.
final class CompletedPurchaseOutcome extends PurchaseOutcome {
  const CompletedPurchaseOutcome(this.purchase);

  final Purchase purchase;

  @override
  List<Object?> get props => [purchase];
}

/// The user closed the store's payment sheet. Not an error: show nothing.
final class CancelledPurchaseOutcome extends PurchaseOutcome {
  const CancelledPurchaseOutcome();
}

/// The store accepted the order but the payment finishes later, such as cash
/// at a shop on Google Play. Nothing is unlocked yet; the purchase appears in
/// `EntitlementRepository.watchPurchases` once paid.
final class PendingPurchaseOutcome extends PurchaseOutcome {
  const PendingPurchaseOutcome();
}

/// The purchase did not happen, for [reason].
final class FailedPurchaseOutcome extends PurchaseOutcome {
  const FailedPurchaseOutcome(this.reason);

  final PurchaseFailureReason reason;

  @override
  List<Object?> get props => [reason];
}

/// Why a purchase failed, as far as the user can act on it.
enum PurchaseFailureReason {
  /// The store could not be reached. Try again later.
  storeUnavailable,

  /// This device or account may not pay, such as parental controls.
  paymentNotAllowed,

  /// The offer no longer exists, such as an expired discount. Ask for a new
  /// offer.
  offerUnavailable,

  /// Anything else the store reported.
  unknown,
}
