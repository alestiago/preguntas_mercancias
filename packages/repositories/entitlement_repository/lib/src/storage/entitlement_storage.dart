import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../models/affiliate.dart';
import '../models/purchase.dart';

/// The local copy of what the user bought, the applied affiliate code, when
/// the user used each limited feature, and the developer override, so the
/// repository answers offline: a data client (ADR 0011).
///
/// Methods surface storage failures to their caller.
abstract interface class EntitlementStorage {
  /// What was saved, or nothing. Entries this version can't read (an
  /// entitlement or store it doesn't know) are left out.
  Future<List<Purchase>> loadPurchases();

  /// Replaces what was saved with [purchases].
  Future<void> savePurchases(List<Purchase> purchases);

  /// The applied affiliate, or null.
  Future<Affiliate?> loadAffiliate();

  /// Saves [affiliate] as the applied one, or removes it when null.
  Future<void> saveAffiliate(Affiliate? affiliate);

  /// When each feature was used. Uses of a feature this version doesn't know
  /// are left out.
  Future<Map<Feature, List<DateTime>>> loadFeatureUses();

  /// Adds one use of [feature] at [at] to what was saved, keeping every other
  /// use, including those of features this version doesn't know.
  Future<void> recordFeatureUse(Feature feature, DateTime at);

  /// The entitlements a developer chose to test with, or null.
  Future<Set<Entitlement>?> loadOverride();

  /// Saves [entitlements] as the override, or removes it when null.
  Future<void> saveOverride(Set<Entitlement>? entitlements);
}
