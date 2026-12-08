# quiz_entitlements

Decides whether the user may use a feature, given what they own and how much
they have used it. Pure Dart, shared by every app.

Not connected to the apps yet: nothing calls it, and no package implements its
repositories.

## Pieces

| Type | What it is |
| --- | --- |
| `Feature` | Something an app can limit: starting a simulacro, creating a preset, seeing every search result |
| `Entitlement` | Something the user owns, like Premium |
| `FeatureRule` | How much of a feature is allowed: unlimited, locked, N uses (ever or per period), a trial from the first use, or the first N items |
| `FeaturePolicy` | One app's rules: the free ones, and what each entitlement gives instead |
| `FeatureAccess` | Answers `check` (ask) and `use` (ask and save the use) with a `FeatureDecision` |
| `FeatureDecision` | Allowed (with the uses left), partial (how many items) or denied (why), plus the `unlocks` that would give more |
| `EntitlementRepository`, `FeatureUsageRepository` | What the user owns and when they used each feature, implemented outside this package |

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

switch (await featureAccess.use(Feature.simulacro)) {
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
