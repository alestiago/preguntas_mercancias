# entitlement_repository

This package tracks access, purchases, store prices and free uses. It saves
the current affiliate code and includes it in offers. Purchase attribution
and discounts are planned separately (C04 and C05).
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md) defines the
repository layer. [ADR 0012](../../../docs/decisions/0012-entitlement-repository.md)
explains why access and purchases share one repository.

`StoreEntitlementRepository` combines two data clients,
a `PurchaseClient`, the device's store (`InAppPurchaseClient` in
[`in_app_purchase_client`](../../clients/in_app_purchase_client/) for the App Store
and the Play Store), and `EntitlementStorage`, the local copy
(`SharedPreferencesEntitlementStorage`). `AppDependencies` supplies each
app's policy. Mercancías selects its client in `createPmPurchaseClient`.
Debug builds use `DemoPurchaseClient` from `package:quiz_app/development.dart`.
Release builds select StoreKit on iOS. Android still needs the Play key, and
web has no real store yet. SCS has no store. Widgetbook and tests use
`FakeEntitlementRepository` from `quiz_app_test`.

## Internals

- `client/` holds `PurchaseClient` and its store-facing types.
  `startPurchase` opens the sheet. The stream reports a purchased, pending,
  cancelled or failed `StoreTransaction`. `fetchOwnedPurchases` only returns
  verified purchases. `finishTransaction` acknowledges delivery.
- `models/` contains the values exposed to features. `storage/` owns the
  local data format. The public import remains `entitlement_repository.dart`.
- `PurchaseCoordinator` listens for payments and handles restores. Fetches
  can overlap. It serializes reconciliation, persistence and acknowledgement,
  discards superseded responses and protects payments received mid-query.
  A stream error or closure resolves the open request as unavailable and
  triggers a sync. Later payments can still unlock access. A closed stream
  blocks new sheets until the client is recreated.
- `PurchaseReconciler` merges verified records without I/O. It keeps the
  latest dated payment in a batch and preserves the deadline of an undated
  replay. A distinct transaction or order ID can identify a new purchase.
  Old copies without the optional `transaction_id` remain readable.

## The contract

| Member | What it answers |
| --- | --- |
| `watchAccess()` | A `FeatureAccess`: the app's policy, what the user owns (or the developer override, in debug builds) and their uses. BLoCs ask it `decide(feature)` to show what is available. |
| `refreshAccess()` | On resume, refresh access and Settings from the local clock. The repository also schedules the next expiration. |
| `use(feature)` | Decides and, when allowed under a rule that counts uses, records one use. One call at a time; never throws. |
| `watchOverride()`, `setOverride(entitlements)` | The entitlements a developer chose in Ajustes to test with. Only `allowsOverride` (debug builds) applies them. |
| `watchPurchases()` | What the user bought: entitlement, store, date, order number. For the Premium status in Ajustes and the receipt. |
| `offerFor(entitlement)` | What buying costs now, as the store formats it, with the applied affiliate if any. Null when this store doesn't sell it; throws `PurchaseStoreUnavailableException` when the store can't be reached. |
| `buy(offer)` | Opens the store's payment sheet. Ends in a `PurchaseOutcome`: completed, cancelled, pending (paid later) or failed with a reason. |
| `restore()` | Asks the store again what the account owns. |
| `applyAffiliateCode(code)` | Checks a code: valid (and now applied), unknown, or unavailable (offline). |
| `watchAffiliate()`, `removeAffiliateCode()` | The applied code, and taking it away. |

## Rules for an implementation

- Prices come from the store (`StorePrice.formatted`), never from the app.
- `buy` and `applyAffiliateCode` never throw. A completed purchase is visible
  to watchers before `buy` returns, even if saving failed.
- A discount the store applies only in its own sheet (App Store offer codes)
  leaves `PurchaseOffer.price` at the regular price; `Affiliate.discountPercent`
  says what to expect.
- `PurchaseStore.id`, `Entitlement.id` and affiliate codes are stored user
  data.

## `StoreEntitlementRepository`

```dart
final repository = StoreEntitlementRepository(
  policy: configuration.featurePolicy,
  allowsOverride: kDebugMode,
  storage: SharedPreferencesEntitlementStorage(keyPrefix: 'preguntas_mercancias'),
  loadAffiliates: () async => const [
    Affiliate(code: 'PEPE20', name: 'Autoescuela Pepe', discountPercent: 20),
  ],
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
  product, so the outcome goes to the purchase in progress.
- **"Already owned"** (bought on another device, or left unfinished) syncs,
  and completes the purchase when the store has it.
- **An unverified purchase** is never delivered nor finished: the Play Store
  refunds it after three days.
- **Without a client** (the web, until C03) nothing is for sale: `offerFor`
  returns null and `restore` returns the local copy.
- **Affiliates.** `loadAffiliates` gives the valid codes, such as a list in the
  app or remote configuration later. The applied affiliate is saved whole, so
  it is known offline.
- **Affiliate rollout.** The app currently supplies an empty catalog.
  Valid codes supplied by a caller accompany offers at the store price.
  The purchase event and store discounts are pending C04 and C05.

- **Uses.** `use` counts a use at once and saves it after; one that can't be
  saved still counts until the app closes. A copy that can't be read counts
  from nothing, so a broken copy never locks a feature.

The local copy is JSON under `<keyPrefix>.purchases`, `<keyPrefix>.affiliate`
and `<keyPrefix>.feature_uses` (feature id to UTC dates), and the override is
a string list under `<keyPrefix>.developer_entitlement_override`, the key
`SettingsRepository` used before. Its field names and ids are stored user data:
`shared_preferences_entitlement_storage_test.dart` pins them.
