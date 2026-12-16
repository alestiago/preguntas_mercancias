# in_app_purchase_client: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **A data client** (ADR 0011). Only apps depend on it. It knows products and
  transactions, not entitlements or the local copy: those are
  `entitlement_repository`'s. Never import it from `quiz_app`'s features.
- **Never report an unchecked purchase as purchased.** On iOS, the purchase
  sheet's product and transaction IDs must match a verified record in
  `currentEntitlements`. Use the date on that record. On Android, the
  signature must match the license key. A failed or impossible check
  is `StoreFailure.unverified`.
- **Keep platform logic in the connections.** Shared calls live in
  `InAppPurchaseConnection`. Test StoreKit matching with injected records and
  client behavior with `_FakeStoreConnection`. Keep the original plugin event
  for acknowledgement.
- **The plugin's behavior is pinned in the README** (versions, Play's
  cancellation without a product, StoreKit's duplicate-product error). Check
  it again when you update any `in_app_purchase*` package.
- **Every failure is a `StoreClientException`** with its `StoreFailure`,
  including an unreachable store; never throw the repository's
  `StoreUnavailableException`.
- **StoreKit 2 only.** Don't call `enableStoreKit1()`; the apps need iOS 15.

Check: `fvm exec ../../../tool/verify.sh --only in_app_purchase_client` (flutter analyze --no-pub, flutter test --no-pub).
