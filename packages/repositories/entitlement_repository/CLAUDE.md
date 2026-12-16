# entitlement_repository: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **No store SDK here.** The store is a `StoreClient`, implemented in its
  own client package (`in_app_purchase_client`). This package never imports
  `in_app_purchase` or a purchase provider.
- **Repository layer** (ADR 0011): no Flutter imports, no other repository. It
  is a Flutter package only for `shared_preferences`, like
  `settings_repository`. It depends on `quiz_entitlements` for the rules
  (`FeaturePolicy`, `FeatureAccess`), never the other way round.
- **Save, then finish.** `StoreClient.finishTransaction` is called only after the
  purchase is saved, and never for an unverified one. Finishing first loses a
  paid purchase if the app dies.
- **A sync replaces one store's purchases**, never another's (a web purchase
  survives a Play sync), and never drops a purchase delivered while it waited.
  `store_entitlement_repository_test.dart` covers both.
- **Reconciliation** lives in `purchases/purchase_reconciler.dart`
  (`applyDelivery`, `applySync`). `PurchaseCoordinator` is the only writer of
  the purchases and serializes writes and acknowledgements; the repository
  only reads them. Store fetches stay outside the queue so a restore never
  blocks a new payment. `DeliveryLedger` holds the ordering rule between
  syncs and deliveries.
- **A client throws only `StoreClientException`.** The repository turns it
  into `StoreUnavailableException` for features (`_askStore`); features never
  see a client's types.
- **Features never ask "is the user Premium?"** Their BLoC follows
  `watchAccess` and calls `use` where a limited feature is used. The rules are
  the app's `FeaturePolicy`, passed to the constructor (ADR 0012).
- **`use` decides and records in one step, one call at a time**, so two taps
  can't both take the last use. Only rules that count uses record one
  (`FeatureAccess.use`): an unlimited feature keeps no history.
- **The developer override counts only with `allowsOverride`** (debug builds,
  set by `quiz_app`'s `app/`). A release build ignores a saved override.
- **Never build a price in the app.** Show `StorePrice.formatted` from the
  store; a discount is the store's, not a cheaper product of ours (plan §5).
- **Stored user data:** `StorePlatform.id` (`purchase_test.dart`), the local
  copy's JSON and keys, including the uses (`<prefix>.feature_uses`)
  (`shared_preferences_entitlement_storage_test.dart`). Uses live in shared
  preferences, not the quiz database, so resetting progress keeps them. An
  entitlement's id is also its store product ID.
- **Keep `FakeEntitlementRepository` (quiz_app_test) in step** with the
  contract: watches emit the current value first, `buy` and `use` never
  throw. It shares the rules (`entitlementsOf`, `FeatureAccess.use`) rather
  than copying them.

Check: `fvm exec ../../../tool/verify.sh --only entitlement_repository` (flutter analyze --no-pub, flutter test --no-pub).
