import 'package:equatable/equatable.dart';

import 'entitlement.dart';
import 'feature.dart';
import 'feature_rule.dart';

/// The rules of one app: what users get for free, and what each entitlement
/// gives instead.
final class FeaturePolicy extends Equatable {
  const FeaturePolicy({this.free = const {}, this.grants = const {}});

  /// Everything unlimited, for an app that sells nothing.
  static const unrestricted = FeaturePolicy();

  /// The rules for users who own nothing. A feature missing here is unlimited.
  final Map<Feature, FeatureRule> free;

  /// The rule each entitlement gives a feature instead of the free one.
  final Map<Entitlement, Map<Feature, FeatureRule>> grants;

  /// The rule that applies to a user who owns [owned]: that of the first owned
  /// entitlement, in the order of [Entitlement.values], that grants one, else
  /// the free rule.
  FeatureRule ruleFor(Feature feature, Set<Entitlement> owned) {
    for (final entitlement in Entitlement.values) {
      if (!owned.contains(entitlement)) continue;
      final granted = grants[entitlement]?[feature];
      if (granted != null) return granted;
    }
    return free[feature] ?? const UnlimitedFeatureRule();
  }

  /// The entitlements a user who owns [owned] could get to use more of
  /// [feature], in the order of [Entitlement.values]. Grants that keep it
  /// locked are left out.
  List<FeatureUnlock> unlocksFor(Feature feature, Set<Entitlement> owned) => [
    for (final entitlement in Entitlement.values)
      if (!owned.contains(entitlement))
        if (grants[entitlement]?[feature] case final rule?)
          if (rule is! LockedFeatureRule)
            FeatureUnlock(entitlement: entitlement, rule: rule),
  ];

  @override
  List<Object?> get props => [free, grants];
}

/// An entitlement a user doesn't own yet, and the rule it would give them.
final class FeatureUnlock extends Equatable {
  const FeatureUnlock({required this.entitlement, required this.rule});

  final Entitlement entitlement;

  /// What the user would get, so a paywall can say "Simulacros ilimitados".
  final FeatureRule rule;

  @override
  List<Object?> get props => [entitlement, rule];
}
