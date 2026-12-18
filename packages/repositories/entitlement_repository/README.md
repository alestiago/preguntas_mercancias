# entitlement_repository

This package tracks access, purchases, store prices and free uses.
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md) defines the
repository layer. [ADR 0012](../../../docs/decisions/0012-entitlement-repository.md)
explains why access and purchases share one repository. Affiliate codes
(attribution and discounts) are planned in
[PURCHASES_PLAN.md](../../../plans/PURCHASES_PLAN.md) (C04 and C05).

`StoreEntitlementRepository` combines two data clients,
a `StoreClient`, the device's store (`InAppPurchaseClient` in
[`in_app_purchase_client`](../../clients/in_app_purchase_client/) for the App Store
and the Play Store), and `EntitlementStorage`, the local copy
(`SharedPreferencesEntitlementStorage`). `AppDependencies` supplies each
app's policy. Mercancías selects its client in `createPmStoreClient`.
Debug builds use `DemoStoreClient` from `package:quiz_app/development.dart`.
Release builds select StoreKit on iOS. Android still needs the Play key, and
the app shell still needs to select the web adapter. SCS has no store. Widgetbook and tests use
`FakeEntitlementRepository` from `quiz_app_test`.

## Web accounts

Construct `StoreEntitlementRepository.web` with a [Repasar web store](../../clients/repasar_client/)
(`WebStoreClient`) and, for recovery and transfers, a `PurchaseOwnershipClient`
for the same account after session admission. Without an ownership client those
operations report `OwnershipFailure.unavailable`. Close and recreate it on account changes. The web
purchase key includes the bank and UID. Existing native keys, free uses and
developer overrides are unchanged. Only a verified grant from a sync unlocks
Premium, with the original server expiry.

Use `startRecovery` followed by `confirmRecovery` for guest receipts. For a
transfer, pass the source proof and explicit consent to `transferPurchase` on
the destination repository. A successful ownership change triggers a sync.
If it returns `refreshPending`, retry `restore()` without submitting a second
ownership change. `requiresReview` preserves both accounts' grants.

## Internals

- `client/` holds `StoreClient` and its store-facing types.
  `startPurchase` opens the sheet. The stream reports a purchased, pending,
  cancelled or failed `StoreTransaction`. `fetchOwnedPurchases` only returns
  verified purchases. `finishTransaction` acknowledges delivery. Every
  failing call throws a `StoreClientException`; the repository turns one
  into the `StoreUnavailableException` features see.
- `models/` contains the values exposed to features. `storage/` owns the
  local data format, and `LocalValue`, one value of the local copy loaded
  once and watched. The public import remains `entitlement_repository.dart`.
- `purchases/`:
  - `PurchaseCoordinator` talks to the store: it listens for payments,
    opens one payment sheet at a time and syncs. It is the only writer of
    the purchases, one change at a time: shown, saved, then finished with
    the store. Fetches stay outside that queue. A stream error or closure
    resolves the open request as unavailable and triggers a sync. Later
    payments can still unlock access. A closed stream blocks new sheets
    until the client is recreated.
  - `DeliveryLedger` keeps the store's answers in order: a sync's answer
    never replaces a later sync's, and never undoes a purchase delivered
    while it waited.
  - `PurchaseReconciler` merges verified records without I/O:
    `applyDelivery` for one purchase, `applySync` for what the account
    owns. It keeps the latest dated payment in a batch and preserves the
    deadline of an undated replay. A distinct transaction or order ID
    (`identity`) can identify a new purchase. Old copies without the
    optional `transaction_id` remain readable.
  - `PurchaseEndTimer` refreshes access when the next purchase ends, with
    the app open.

## The contract

| Member | What it answers |
| --- | --- |
| `watchAccess()` | A `FeatureAccess`: the app's policy, what the user owns (or the developer override, in debug builds) and their uses. BLoCs ask it `decide(feature)` to show what is available. |
| `refreshAccess()` | On resume, refresh access and Settings from the local clock. The repository also refreshes when the next purchase ends. |
| `use(feature)` | Decides and, when allowed under a rule that counts uses, records one use. One call at a time; never throws. |
| `watchOverride()`, `setOverride(entitlements)` | The entitlements a developer chose in Ajustes to test with. Only `allowsOverride` (debug builds) applies them. |
| `watchPurchases()` | What the user bought: entitlement, store, date, order number. For the Premium status in Ajustes and the receipt. |
| `offerFor(entitlement)` | What buying costs now, as the store formats it. Null when this store doesn't sell it; throws `StoreUnavailableException` when the store can't be reached. |
| `buy(offer)` | Opens the store's payment sheet. Ends in a `PurchaseOutcome`: completed, cancelled, pending (paid later) or failed with a reason. |
| `restore()` | Asks the store again what the account owns. |

## Rules for an implementation

- Prices come from the store (`StorePrice.formatted`), never from the app.
- `buy` never throws. A completed purchase is visible to watchers before
  `buy` returns, even if saving failed.
- `StorePlatform.id` and `Entitlement.id` are stored user data.

## `StoreEntitlementRepository`

```dart
final repository = StoreEntitlementRepository(
  policy: configuration.featurePolicy,
  allowsOverride: kDebugMode,
  storage: SharedPreferencesEntitlementStorage(keyPrefix: 'preguntas_mercancias'),
  client: InAppPurchaseClient.playStore(licenseKey: playLicenseKey),
);
```

- **Products.** An entitlement's store product has its id as product ID:
  `Entitlement.premium` is "premium" on both stores.
- **On creation** it reads the local copy, listens to the store's
  transactions, and syncs: what the store says the account owns replaces that
  store's purchases in the local copy (a refund goes away; a web purchase
  stays). A failed sync, offline say, changes nothing. A purchase delivered
  while the sync waits for the store is kept.
- **A purchase is saved, then finished.** If saving fails it stays owned until
  the app closes and isn't finished, so the store delivers it again.
- **One purchase at a time.** A second `buy` while the store's sheet is open
  gets the first one's outcome. Google Play reports a cancellation without a
  product (a null `productId`), so the outcome goes to the purchase in
  progress.
- **"Already owned"** (bought on another device, or left unfinished) syncs,
  and completes the purchase when the store has it.
- **An unverified purchase** is never delivered nor finished: the Play Store
  refunds it after three days.
- **Without a client** nothing is for sale: `offerFor`
  returns null and `restore` returns the local copy.
- **Uses.** `use` counts a use at once and saves it after; one that can't be
  saved still counts until the app closes. A copy that can't be read counts
  from nothing, so a broken copy never locks a feature.

The local copy is JSON under `<keyPrefix>.purchases` and
`<keyPrefix>.feature_uses` (feature id to UTC dates), and the override is a
string list under `<keyPrefix>.developer_entitlement_override`, the key
`SettingsRepository` used before. Its field names and ids are stored user data:
`shared_preferences_entitlement_storage_test.dart` pins them. Builds before
2026-12-16 could save an applied affiliate under `<keyPrefix>.affiliate`;
nothing reads it now, and no release ever wrote one.
