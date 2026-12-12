# purchase_repository: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **No store SDK here.** The store is a `PurchaseClient`, implemented in its
  own client package (`in_app_purchase_client`). This package never imports
  `in_app_purchase` or a purchase provider.
- **Repository layer** (ADR 0011): no Flutter imports, no other repository. It
  is a Flutter package only for `shared_preferences`, like
  `settings_repository`. It depends on `quiz_entitlements` for `Entitlement`
  and `EntitlementRepository`, never the other way round.
- **Save, then finish.** `PurchaseClient.finish` is called only after the
  purchase is saved, and never for an unverified one. Finishing first loses a
  paid purchase if the app dies.
- **A sync replaces one store's purchases**, never another's (a web purchase
  survives a Play sync), and never drops a purchase delivered while it waited.
  `store_purchase_repository_test.dart` covers both.
- **Features never ask "is the user Premium?"** They ask `FeatureAccess`
  (`quiz_entitlements`). This repository is for the paywall, Ajustes and the
  receipt.
- **Never build a price in the app.** Show `StorePrice.formatted` from the
  store; a discount is the store's, not a cheaper product of ours (plan §5).
- **Stored user data:** `PurchaseStore.id` (`purchase_test.dart`), and the
  local copy's JSON (`shared_preferences_purchase_storage_test.dart`). An
  entitlement's id is also its store product ID.
- **Keep `FakePurchaseRepository` (quiz_app_test) in step** with the
  contract: watches emit the current value first, `buy` and
  `applyAffiliateCode` never throw, an unknown code changes nothing.

Check: `fvm exec ../../../tool/verify.sh --only purchase_repository` (flutter analyze --no-pub, flutter test --no-pub).
