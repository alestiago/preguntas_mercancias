import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'models/affiliate.dart';
import 'models/purchase.dart';
import 'models/purchase_offer.dart';
import 'models/purchase_outcome.dart';

/// What the user may use, what they bought, what buying costs, and the
/// affiliate code applied to offers (ADR 0011, ADR 0012).
///
/// Features never ask whether the user is Premium: their BLoC follows
/// [watchAccess] to show what is available, and calls [use] where a limited
/// feature is used. The rules are the app's `FeaturePolicy`, given to the
/// implementation, so the same calls give different answers in each app.
///
/// The store and the purchase provider are the implementation's business:
/// features never learn which one is behind it. Identity is the store account,
/// so there is no sign-in. Everything is answered offline, from a local copy
/// of the purchases and the uses.
///
/// Watch operations emit the current value on subscription, then each change.
/// The component that creates the repository owns it and must call [close]
/// after all consumers have stopped listening.
abstract interface class EntitlementRepository {
  /// What the user may use: the app's policy, the entitlements the app treats
  /// the user as owning (their purchases, or in a debug build the developer
  /// override) and their uses. A new value after each purchase, restore,
  /// sync, use, override change, expiration or refresh.
  Stream<FeatureAccess> watchAccess();

  /// Re-evaluates access and purchase status against the device clock when
  /// the app resumes. Works offline.
  Future<void> refreshAccess();

  /// Decides whether the user may use [feature] now and, when the decision is
  /// [AllowedFeatureDecision], records one use. Returns the decision from
  /// before the use, so its `remaining` counts this one.
  ///
  /// Calls run one at a time, so two quick taps can't both take the last
  /// use. Never throws: a use that can't be saved still counts until the app
  /// closes.
  Future<FeatureDecision> use(Feature feature);

  /// The entitlements a developer chose to test the app with, or null to use
  /// the purchases. Only debug builds apply it to [watchAccess].
  Stream<Set<Entitlement>?> watchOverride();

  /// Tests the app as if the user owned exactly [entitlements], or with their
  /// purchases when null. Throws when it can't be saved.
  Future<void> setOverride(Set<Entitlement>? entitlements);

  /// What the user bought, from the local copy first, then after each
  /// purchase, restore, sync, expiration or refresh. It keeps a purchase that has
  /// ended (`Purchase.endsAt`) until the store stops reporting it.
  Stream<List<Purchase>> watchPurchases();

  /// The store price for [entitlement] and any applied affiliate. The code
  /// alone never changes the price.
  ///
  /// Returns null when this store doesn't sell [entitlement]. Throws a
  /// [PurchaseStoreUnavailableException] when the store can't be reached, so
  /// the paywall can offer to try again rather than show a price of its own.
  Future<PurchaseOffer?> offerFor(Entitlement entitlement);

  /// Opens the store's payment sheet for [offer] and waits for the user.
  ///
  /// Never throws. A completed purchase is visible to [watchPurchases]
  /// before this returns. If writing fails it remains in memory and the
  /// store can redeliver it. A lost connection can still be reconciled later.
  Future<PurchaseOutcome> buy(PurchaseOffer offer);

  /// Asks the store what this account owns and replaces the local copy with
  /// it. Returns the entitlements owned afterwards, without those of purchases
  /// that have ended.
  ///
  /// Throws a [PurchaseStoreUnavailableException] when the store can't be
  /// reached; the local copy is then unchanged.
  Future<Set<Entitlement>> restore();

  /// Checks [code], ignoring case and surrounding spaces. When it is valid,
  /// it replaces any code applied before. Offers carry the affiliate.
  /// Purchase attribution and store discounts are still planned.
  ///
  /// Never throws: an unknown code or a failed check changes nothing.
  Future<AffiliateCodeCheck> applyAffiliateCode(String code);

  /// The affiliate whose code is applied, or null, on subscription and after
  /// each change.
  Stream<Affiliate?> watchAffiliate();

  /// Removes the applied code from subsequent offers.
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
