# quiz_entitlements

Decides whether the user may use a feature, given what they own and how much
they have used it. Pure Dart, shared by every app, with no storage of its own:
[`entitlement_repository`](../repositories/entitlement_repository/) keeps the
purchases and the uses, and builds a `FeatureAccess` from them (ADR 0012).

## Pieces

| Type | What it is |
| --- | --- |
| `Feature` | Something an app can limit: starting the official exam or a simulacro, creating a preset, seeing every search result |
| `Entitlement` | Something the user owns, like Premium |
| `FeatureRule` | How much of a feature is allowed: unlimited, locked, N uses (ever or per period), a trial from the first use, or the first N items |
| `FeaturePolicy` | One app's rules: the free ones, and what each entitlement gives instead |
| `FeatureAccess` | What the user may use at one moment: the policy, what they own, when they used each feature. `decide(feature)` answers with a `FeatureDecision` |
| `FeatureUsage` | What `FeatureAccess.usageOf(feature)` reports, to show the limits: the rule that applies, the uses that count, and when one is given back or a trial ends |
| `FeatureDecision` | Allowed (with the uses left), partial (how many items) or denied (why), plus the `unlocks` that would give more |

## Example

```dart
const policy = FeaturePolicy(
  free: {
    Feature.simulacro: UsageLimitFeatureRule(3),
    Feature.customPreset: LockedFeatureRule(),
    Feature.fullSearch: PreviewFeatureRule(3),
  },
  grants: {
    Entitlement.premium: {
      Feature.simulacro: UnlimitedFeatureRule(),
      Feature.customPreset: UnlimitedFeatureRule(),
      Feature.fullSearch: UnlimitedFeatureRule(),
    },
  },
);

// In a BLoC: entitlementRepository.watchAccess() gives FeatureAccess values
// to show, and use() decides and saves the use in one step.
switch (await entitlementRepository.use(Feature.simulacro)) {
  case AllowedFeatureDecision():
    startSimulacro();
  case DeniedFeatureDecision(:final suggestedEntitlement?):
    showPaywall(suggestedEntitlement);
  case DeniedFeatureDecision() || PartialFeatureDecision():
    hideEntryPoint();
}
```

Other rules: `UsageLimitFeatureRule(1, window: Duration(days: 1))` for one a
day, `TrialPeriodFeatureRule(Duration(days: 7))` for a week from the first use.
