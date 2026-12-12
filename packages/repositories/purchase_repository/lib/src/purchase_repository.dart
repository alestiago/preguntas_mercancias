import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'affiliate.dart';
import 'purchase.dart';
import 'purchase_offer.dart';
import 'purchase_outcome.dart';

/// What the user bought, what buying costs, and the affiliate code that
/// attributes (and maybe discounts) a purchase (ADR 0011).
///
/// The store and the purchase provider are the implementation's business:
/// features never learn which one is behind it. Identity is the store account,
/// so there is no sign-in.
///
/// As an [EntitlementRepository] it answers [current] offline, from a local
/// copy of the purchases that every purchase, restore and sync updates.
///
/// Watch operations emit the current value on subscription, then each change.
/// The component that creates the repository owns it and must call [close]
/// after all consumers have stopped listening.
abstract interface class PurchaseRepository implements EntitlementRepository {
  /// The entitlements the user owns, from the local copy. Never waits for
  /// the store.
  @override
  Future<Set<Entitlement>> current();

  /// What the user bought, from the local copy first, then after each
  /// purchase, restore or sync that changes it.
  Stream<List<Purchase>> watchPurchases();

  /// What buying [entitlement] costs now, with the applied affiliate's
  /// discount where the store allows one.
  ///
  /// Returns null when this store doesn't sell [entitlement]. Throws a
  /// [PurchaseStoreUnavailableException] when the store can't be reached, so
  /// the paywall can offer to try again rather than show a price of its own.
  Future<PurchaseOffer?> offerFor(Entitlement entitlement);

  /// Opens the store's payment sheet for [offer] and waits for the user.
  ///
  /// Never throws: every way it can end is a [PurchaseOutcome]. A completed
  /// purchase is in the local copy, and in [watchPurchases], before this
  /// returns.
  Future<PurchaseOutcome> buy(PurchaseOffer offer);

  /// Asks the store what this account owns and replaces the local copy with
  /// it. Returns the entitlements owned afterwards.
  ///
  /// Throws a [PurchaseStoreUnavailableException] when the store can't be
  /// reached; the local copy is then unchanged.
  Future<Set<Entitlement>> restore();

  /// Checks [code], ignoring case and surrounding spaces. When it is valid,
  /// it replaces any code applied before: later offers carry its discount, and
  /// later purchases are attributed to its affiliate.
  ///
  /// Never throws: an unknown code or a failed check changes nothing.
  Future<AffiliateCodeCheck> applyAffiliateCode(String code);

  /// The affiliate whose code is applied, or null, on subscription and after
  /// each change.
  Stream<Affiliate?> watchAffiliate();

  /// Removes the applied code. Later offers have no discount, and later
  /// purchases no affiliate. Purchases already made keep theirs.
  Future<void> removeAffiliateCode();

  /// Releases the resources the repository owns.
  ///
  /// Consumers must cancel subscriptions and stop using the repository first.
  Future<void> close();
}

/// The store could not be reached, for example offline.
final class PurchaseStoreUnavailableException implements Exception {
  const PurchaseStoreUnavailableException([this.cause]);

  /// What the store or provider reported, for logs.
  final Object? cause;

  @override
  String toString() => 'PurchaseStoreUnavailableException: $cause';
}
