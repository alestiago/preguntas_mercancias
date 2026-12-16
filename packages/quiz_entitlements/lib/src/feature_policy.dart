import 'package:equatable/equatable.dart';

import 'entitlement.dart';
import 'feature.dart';
import 'feature_rule.dart';

/// The rules of one app: what users get for free, what each entitlement
/// gives instead, and how long each one lasts once bought.
final class FeaturePolicy extends Equatable {
  const FeaturePolicy({
    this.free = const {},
    this.grants = const {},
    this.durations = const {},
  });

  /// Everything unlimited, for an app that sells nothing.
  static const unrestricted = FeaturePolicy();

  /// The rules for users who own nothing. A feature missing here is unlimited.
  final Map<Feature, FeatureRule> free;

  /// The rule each entitlement gives a feature instead of the free one.
  final Map<Entitlement, Map<Feature, FeatureRule>> grants;

  /// How long each entitlement lasts from the day it is bought. One missing
  /// never ends.
  ///
  /// The repository that keeps the purchases ends each one after this time,
  /// and the Premium sheet and Ajustes say until when. The sheet's copy says
  /// "un año", so a different duration needs new copy.
  final Map<Entitlement, Duration> durations;

  /// When an [entitlement] bought at [purchasedAt] ends, after its
  /// [durations] entry. Null when it never ends.
  DateTime? endsAtFor(Entitlement entitlement, DateTime purchasedAt) =>
      switch (durations[entitlement]) {
        final duration? => purchasedAt.add(duration),
        null => null,
      };

  /// The rule that applies to a user who owns [owned]: that of the first owned
  /// entitlement, in the order of [Entitlement.values], that grants one, else
  /// the free rule.
  FeatureRule ruleFor(Feature feature, Set<Entitlement> owned) =>
      _ownedGrant(feature, owned)?.rule ?? _freeRule(feature);

  /// The entitlement of [owned] that gives the user [feature] by a rule other
  /// than the free one, so a screen can mark the feature as that
  /// entitlement's even once it is bought. Null when the free rule applies,
  /// or an entitlement gives the same.
  Entitlement? grantedBy(Feature feature, Set<Entitlement> owned) {
    final grant = _ownedGrant(feature, owned);
    if (grant == null || grant.rule == _freeRule(feature)) return null;
    return grant.entitlement;
  }

  /// The features [entitlement] gives more of than the free rules, in the
  /// order of [Feature.values]. Grants that keep a feature locked are left
  /// out.
  List<Feature> improvedBy(Entitlement entitlement) => [
    for (final feature in Feature.values)
      if (grants[entitlement]?[feature] case final rule?)
        if (rule is! LockedFeatureRule && rule != _freeRule(feature)) feature,
  ];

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

  FeatureRule _freeRule(Feature feature) =>
      free[feature] ?? const UnlimitedFeatureRule();

  /// The first entitlement of [owned], in the order of [Entitlement.values],
  /// that grants [feature] a rule, with that rule. It is the one that applies.
  ({Entitlement entitlement, FeatureRule rule})? _ownedGrant(
    Feature feature,
    Set<Entitlement> owned,
  ) {
    for (final entitlement in Entitlement.values) {
      if (!owned.contains(entitlement)) continue;
      if (grants[entitlement]?[feature] case final rule?) {
        return (entitlement: entitlement, rule: rule);
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [free, grants, durations];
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
