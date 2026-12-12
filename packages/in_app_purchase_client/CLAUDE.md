# in_app_purchase_client: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **A data client** (ADR 0011). Only apps depend on it. It knows products and
  transactions, not entitlements, affiliates or the local copy: those are
  `entitlement_repository`'s. Never import it from `quiz_app`'s features.
- **Never report an unchecked purchase as purchased.** On iOS, the purchase
  sheet's result is unchecked: it counts only once it is in
  `currentEntitlements`. On Android, the signature must match the license
  key. A failed or impossible check is `StoreFailure.unverified`.
- **Rules go in `InAppPurchaseClient`, not in the connections.** The
  connections are untested glue over the plugin; keep them to one plugin call
  each, and test new behavior through `_FakeStoreConnection`.
- **The plugin's behavior is pinned in the README** (versions, Play's
  cancellation without a product, StoreKit's duplicate-product error). Check
  it again when you update any `in_app_purchase*` package.
- **StoreKit 2 only.** Don't call `enableStoreKit1()`; the apps need iOS 15.

Check: `fvm exec ../../tool/verify.sh --only in_app_purchase_client` (flutter analyze --no-pub, flutter test --no-pub).
