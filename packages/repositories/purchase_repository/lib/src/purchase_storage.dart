import 'affiliate.dart';
import 'purchase.dart';

/// The local copy of what the user bought and the applied affiliate code, so
/// the repository answers offline: a data client (ADR 0011).
///
/// Methods surface storage failures to their caller.
abstract interface class PurchaseStorage {
  /// What was saved, or nothing. Entries this version can't read (an
  /// entitlement or store it doesn't know) are left out.
  Future<List<Purchase>> loadPurchases();

  /// Replaces what was saved with [purchases].
  Future<void> savePurchases(List<Purchase> purchases);

  /// The applied affiliate, or null.
  Future<Affiliate?> loadAffiliate();

  /// Saves [affiliate] as the applied one, or removes it when null.
  Future<void> saveAffiliate(Affiliate? affiliate);
}
