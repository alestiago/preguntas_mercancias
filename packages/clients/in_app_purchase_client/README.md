# in_app_purchase_client

The `PurchaseClient` of [`entitlement_repository`](../../repositories/entitlement_repository/)
for the App Store and the Play Store, through Flutter's
[`in_app_purchase`](https://pub.dev/packages/in_app_purchase): a data client
(ADR 0011). Only apps depend on it; features receive a `EntitlementRepository`
and never import a store plugin. The store setup (products, testers, sandbox)
is in Appendix A of [the purchases plan](../../../plans/PURCHASES_PLAN.md).

## Usage

```dart
final client = switch (defaultTargetPlatform) {
  TargetPlatform.iOS => InAppPurchaseClient.appStore(),
  TargetPlatform.android => InAppPurchaseClient.playStore(licenseKey: playLicenseKey),
  _ => null, // The web has no store yet: nothing is for sale.
};
```

`licenseKey` is the app's base64 RSA public key, from Play Console > Monetize
with Play > Monetization setup > Licensing. It is public (every installed app
carries it). A malformed one throws a `FormatException` at start-up.

## Checks on the device

There is no server, so every paid purchase is checked here before it is
reported as purchased. One that fails is reported as `StoreFailure.unverified`
and never finished.

| Store | Check |
| --- | --- |
| App Store | StoreKit 2 checks each transaction's signature, but the plugin reports the purchase sheet's result without that check. Both product ID and transaction ID must match a verified `Transaction.currentEntitlements` record. Its date determines expiration. The original event is retained for completion. |
| Play Store | The purchase's JSON is checked against its signature with the license key (SHA1withRSA, `GooglePlaySignature`). |

Both stop a fake store, not a modified app; for a cheap product that is
accepted (plan, Appendix A).

## The product: a year of Premium

Premium lasts a year, paid once and never renewed (ADR 0012). Neither store
has a one-time product that ends, so each sells it as a subscription that
doesn't renew. The client buys both with `buyNonConsumable`, as it does any
product, and knows nothing of how long they last: the repository ends a
purchase a year after the day it was paid (`FeaturePolicy.expirationFor`).

| Store | Product `premium` | What `fetchOwnedPurchases()` returns |
| --- | --- | --- |
| App Store | A non-renewing subscription. | Its latest transaction, also after the year: Apple doesn't know when it ends. It can be bought again at any time. |
| Play Store | A subscription with one prepaid base plan of one year, and no offers. | The purchase while the plan runs; not once it has ended, when it can be bought again. |

## What the account owns

| Store | `fetchOwnedPurchases()` |
| --- | --- |
| App Store | `Transaction.currentEntitlements`: checked, and without refunded purchases. No `AppStore.sync()`: StoreKit 2 keeps them in step itself. |
| Play Store | `queryPastPurchases()`: paid ones only (not pending), each checked. A refunded purchase is no longer there. |

## Plugin behavior it relies on

Checked against `in_app_purchase` 3.3.2, `in_app_purchase_storekit` 0.4.17
and `in_app_purchase_android` 0.5.5. Check again when updating them.

- StoreKit 2 is the default from iOS 15. StoreKit 1 isn't supported: the
  App Store connection throws if it is turned on.
- Google Play reports a cancelled purchase without a product ID.
- StoreKit refuses a purchase while one of the same product is unfinished
  (`storekit_duplicate_product_object`): reported as `alreadyOwned`, so the
  repository syncs.
- Play's `buyNonConsumable` only says whether the sheet opened. When it
  didn't, the client asks what the account owns to tell "already owned" from
  "unavailable".
- Play's acknowledgement result is dropped by the plugin's facade. A purchase
  left unacknowledged comes back unacknowledged at the next sync, which
  finishes it again.
- Play lists a subscription once per offer, each with its offer token, and
  `buyNonConsumable` passes the token of the details it is given. The client
  shows and buys the first, so the product should have one base plan and no
  offers. `queryPastPurchases` asks for one-time products and subscriptions.
- StoreKit 2's `currentEntitlements` holds the latest transaction of each
  non-renewing subscription, finished or not.
- **No discount offers.** `in_app_purchase_android` gives one-time products
  only their price list, with no offer token, so a Play discount offer can't
  be bought. App Store offer codes (`presentCodeRedemptionSheet`) aren't wired
  yet (plan C05).

## Tests

`InAppPurchaseConnection` shares the plugin calls. The client tests cover
event translation and completing the original event. The Apple connection
tests inject StoreKit records for repeat purchases and verify both IDs and
the paid date. Real store setup and sandbox testing are pending (Appendix A).
`GooglePlaySignature` is tested against a key pair made with openssl.
