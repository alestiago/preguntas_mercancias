# quiz_entitlements: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **Pure Dart only.** No Flutter, no Drift, no store plugin. Storage and
  purchases implement `FeatureUsageRepository` and `EntitlementRepository`
  elsewhere (a repository package, the store adapter), so they depend on this
  package and not the other way round.
- **`Feature.id` and `Entitlement.id` are stored user data.** Never change them
  after a release. `feature_test.dart` pins them.
- **Features never ask "is the user Premium?".** They ask `FeatureAccess` and
  act on the decision. What is limited, and how, is each app's `FeaturePolicy`
  (ADR 0007).
- **A new kind of limit is a new `FeatureRule` variant.** The sealed switch in
  `FeatureAccess.check` then shows where to handle it.
- **`check` never saves a use; `use` saves one only when allowed.** Call `use`
  where the use happens (a simulacro starting, not resuming).

Check: `fvm exec ../../tool/verify.sh --only quiz_entitlements` (dart analyze, dart test).
