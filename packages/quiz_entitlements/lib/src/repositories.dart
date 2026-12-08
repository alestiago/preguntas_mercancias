import 'entitlement.dart';
import 'feature.dart';

/// What the user owns.
abstract interface class EntitlementRepository {
  /// The entitlements owned now. Implementations answer offline, from a local
  /// copy of the purchases.
  Future<Set<Entitlement>> current();
}

/// When the user used each feature.
abstract interface class FeatureUsageRepository {
  /// Every use of [feature], in any order.
  Future<List<DateTime>> usesOf(Feature feature);

  /// Saves one use of [feature] at [at].
  Future<void> record(Feature feature, DateTime at);
}
