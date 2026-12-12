# quiz_entitlements: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **Pure Dart only, and no storage.** No Flutter, no Drift, no store plugin,
  no repository interfaces. `entitlement_repository` keeps what the user owns
  and used, and builds `FeatureAccess` values from them, so it depends on this
  package and not the other way round (ADR 0012).
- **`Feature.id` and `Entitlement.id` are stored user data.** Never change them
  after a release. `feature_test.dart` pins them.
- **Features never ask "is the user Premium?".** Their BLoC asks
  `FeatureAccess.decide` (or `EntitlementRepository.use`) and acts on the
  decision. What is limited, and how, is each app's `FeaturePolicy`
  (ADR 0007).
- **A new kind of limit is a new `FeatureRule` variant.** The sealed switches in
  `FeatureAccess.decide` and `FeatureAccess.usageOf` then show where to
  handle it.
- **`decide` never saves a use.** `EntitlementRepository.use` saves one only
  when allowed. Call it where the use happens (a simulacro starting, not
  resuming).

Check: `fvm exec ../../tool/verify.sh --only quiz_entitlements` (dart analyze, dart test).
