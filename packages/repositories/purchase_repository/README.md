# purchase_repository

What the user bought, what buying Premium costs, and the affiliate codes (a
driving school's, say) that attribute a purchase and may discount it. The
repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md).

`StorePurchaseRepository` implements it over two data clients (ADR 0011):
a `PurchaseClient`, the device's store (`InAppPurchaseClient` in
[`in_app_purchase_client`](../../in_app_purchase_client/) for the App Store
and the Play Store), and a `PurchaseStorage`, the local copy
(`SharedPreferencesPurchaseStorage`). No app uses it yet (plan C01, step 3).
Tests and Widgetbook use `FakePurchaseRepository` from `quiz_app_test`.

## The contract

| Member | What it answers |
| --- | --- |
| `current()` | The owned entitlements, offline, from a local copy. It makes the repository an `EntitlementRepository` for `FeatureAccess`. |
| `watchPurchases()` | What the user bought: entitlement, store, date, order number. For the Premium status in Ajustes and the receipt. |
| `offerFor(entitlement)` | What buying costs now, as the store formats it, with the applied code's discount. Null when this store doesn't sell it; throws `PurchaseStoreUnavailableException` when the store can't be reached. |
| `buy(offer)` | Opens the store's payment sheet. Ends in a `PurchaseOutcome`: completed, cancelled, pending (paid later) or failed with a reason. |
| `restore()` | Asks the store again what the account owns. |
| `applyAffiliateCode(code)` | Checks a code: valid (and now applied), unknown, or unavailable (offline). |
| `watchAffiliate()`, `removeAffiliateCode()` | The applied code, and taking it away. |

## Rules for an implementation

- Prices come from the store (`StorePrice.formatted`), never from the app.
- `buy` and `applyAffiliateCode` never throw. A completed purchase is in the
  local copy before `buy` returns.
- A discount the store applies only in its own sheet (App Store offer codes)
  leaves `PurchaseOffer.price` at the regular price; `Affiliate.discountPercent`
  says what to expect.
- `PurchaseStore.id`, `Entitlement.id` and affiliate codes are stored user
  data.

## `StorePurchaseRepository`

```dart
final repository = StorePurchaseRepository(
  storage: SharedPreferencesPurchaseStorage(keyPrefix: 'preguntas_mercancias'),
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
- **Discounts aren't applied yet.** `in_app_purchase` can't buy a Play
  discount offer on a one-time product, and App Store offer codes are redeemed
  in Apple's own sheet (plan §5, Appendix A). `offerFor` gives the regular
  price, with the applied affiliate for attribution.

The local copy is JSON under `<keyPrefix>.purchases` and
`<keyPrefix>.affiliate`. Its field names and ids are stored user data:
`shared_preferences_purchase_storage_test.dart` pins them.
