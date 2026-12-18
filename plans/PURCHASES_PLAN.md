---
status: draft
updated: 2026-12-16
issue: none yet
---

# Plan: purchases, restore and affiliate codes

Let users buy Premium on iOS (App Store), Android (Play Store) and the web,
restore what they bought, and tell which affiliate (a driving school, a
teacher) a purchase came from, optionally with a discount.

## 1. Starting point

`packages/quiz_entitlements` decides what a user may use (`FeaturePolicy`,
`FeatureAccess`, `FeatureDecision`), and `entitlement_repository` (formerly
`purchase_repository`) keeps what the user bought and used, under each app's
policy ([ADR 0012](../docs/decisions/0012-entitlement-repository.md)). Every
app has one. Mercancías supplies its store through `createPmStoreClient`.
Debug builds use a demo client until store setup is complete. Premium grants
365 days, paid once with no renewal (§7 Q1).

## 2. Goals and non-goals

Goals:

- One purchase API for features and BLoCs, whatever the store.
- `EntitlementRepository.watchAccess()` answers offline, from a local copy, as
  its contract requires.
- A "Restaurar compras" action on every platform.
- Web guests can buy and use Premium immediately. Linking Google is optional
  and can happen later, including after payment.
- Every purchase can be attributed to an affiliate code, on every platform.
- Affiliate discounts, where each store allows them.

Non-goals:

- No accounts in the mobile apps. Identity is the store account.
- No checkout of our own inside the iOS or Android apps (store rules).
- Native store purchases stay on their existing path. The Repasar API
  handles web checkout and recovery only for C03.

## 3. Architecture

It follows the shape of `analytics_repository` and `posthog_analytics_client`
(ADR 0011): a repository that knows nothing about the provider, and a client
package that implements the repository's interface.

| Package | Role |
| --- | --- |
| `packages/repositories/entitlement_repository` (no Flutter imports) | **Implemented (2026-12-12).** `EntitlementRepository`: `watchAccess()`, `refreshAccess()`, `use(feature)`, `watchOverride()`, `setOverride(entitlements)` (ADR 0012), `watchPurchases()`, `offerFor(entitlement)`, `buy(offer)`, `restore()`. The affiliate members were removed on 2026-12-16 until C04 builds them (decision log). `StoreEntitlementRepository` implements it over a `StoreClient` (the store) and a `EntitlementStorage` (the local copy, `SharedPreferencesEntitlementStorage`). |
| `packages/clients/in_app_purchase_client` | **Done (2026-12-12).** `InAppPurchaseClient` implements `StoreClient` for the App Store and the Play Store with `in_app_purchase`, and checks each purchase on the device. The only package that depends on a store SDK. |
| `quiz_app` `lib/src/app/` | Creates the repository with the app's `featurePolicy` and the client supplied by the app. Refreshes access on resume. Features keep asking the repository's access only (ADR 0007, ADR 0011, ADR 0012). |
| `packages/quiz_app_test` | `FakeEntitlementRepository` (done) for tests and Widgetbook. |

**Provider: the stores' own plugin, `in_app_purchase` (decided 2026-12-12,
§7 Q6).** RevenueCat (`purchases_flutter`) was the alternative: one catalog
and dashboard, and web billing in beta. At the expected sales it would cost
nothing, but a one-time product needs nothing from it that the plugin can't
do on the device, and it adds a service that holds the receipts. Appendix A
is the setup. The proposed web `StoreClient` (C03, §A.5) uses the
[Repasar API](../services/api/README.md) for Stripe purchases and restores.

**Local copy.** The owned entitlements are saved after every purchase,
restore and start-up sync, keyed by `Entitlement.id` (stored user data: never
renamed). `SharedPreferencesEntitlementStorage` keeps purchase dates,
deadlines, order numbers and optional transaction IDs. The app can read
copies written before the transaction ID was added.

## 4. Restoring purchases

The repository implements `restore()`. The buttons below are planned.

| Platform | Behavior |
| --- | --- |
| iOS | A "Restaurar compras" button on the paywall and in Ajustes. App Review requires it. |
| Android | Purchases sync on start. The same button is there for when that fails. |
| Web | Restore automatically for the same guest or linked account. On a new browser, offer Google sign-in for linked accounts and email recovery for unlinked purchases (§A.5). |

## 5. Affiliate codes

Two separate things: knowing where a purchase came from (attribution), and
making it cheaper (discount).

**Planned attribution (C04).** Nothing of it is in the code: the first
affiliate support (a code applied to offers, never sold through) was removed
on 2026-12-16 so the repository only has what the app uses. C04 adds it
back. The user enters a code, or opens a link
such as `?ref=autoescuela-pepe`. The app saves it (`EntitlementRepository`) and
sends it with each purchase as a property to PostHog. Reports per affiliate,
and commissions if any, come from PostHog. No store involved.

**Discount (different in each store).**

| Store | Mechanism |
| --- | --- |
| App Store | Offer codes. Apple extended them to non-consumables, and they allow custom codes such as `PEPE20`. Some developers report failed redemptions for non-consumables, so test it early. |
| Play Store | No native code for a partial discount (checked 2026-12-11). Promo codes only make a one-time product free: Play generates them, each works once, up to 500 per quarter per app, and custom codes such as `PEPE20` exist only for subscriptions. Discount offers on one-time products (Billing Library 8) take a percentage or a fixed amount off, but who gets one depends on country, purchase limit and dates, not on a code: the app gets every offer the user qualifies for and picks one at checkout. See below. |
| Web | Stripe coupons and promotion codes. |

**Android options.** Each affiliate's discount on Android is one of:

- **Free licenses only.** The affiliate gets a batch of promo codes to hand
  out (500 per quarter, shared by every affiliate). No partial discount.
- **App-chosen discount offer.** One discount offer in Play Console (say 20%
  off). The app checks the affiliate code, and if it is valid, buys with that
  offer's token instead of the full price. The price is still Play's and the
  payment still goes through Play, so it is not our own cheaper product. But
  the offer isn't really locked: anyone who reverses the app or shares a
  code gets it. It needs `purchases_flutter` to expose one-time product
  offers, which is not checked yet, and Play's payments policy to allow it,
  which is not read yet.
- **Attribution only.** No discount on Android.

See §7 Q4.

**To avoid:** a cheaper product of our own, unlocked by our own code. Apple can
reject it (App Review Guideline 3.1.1). Use each store's mechanism instead.

## 6. Items

| ID | Item |
| --- | --- |
| C00 | Done: the `EntitlementRepository` contract and its models, with no implementation, and `FakeEntitlementRepository` in `quiz_app_test`. |
| C01 | Repository and client selection implemented. Mercancías uses the demo in debug, StoreKit on iOS and no Android store until the Play key is configured. Complete setup before releasing the limits. |
| C02 | Done (2026-12-12): `in_app_purchase_client` for iOS and Android, with restore. Left: the store setup (Appendix A), and a test on each store. |
| C03 | Web guest checkout, optional Google linking and purchase recovery (§A.5). Ship recovery with the first paid release. |
| C04 | Affiliate attribution: code entry and `?ref=` link, and the purchase event with the affiliate in PostHog. |
| C05 | Store-native affiliate discounts (§5). |
| C06 | An ADR for the store/repository boundary and the affiliate model. |

## 7. Open questions

1. ~~Is Premium a one-time purchase, as `Entitlement.premium` says, or will
   there be a subscription?~~ **Decided 2026-12-14: a year of Premium, paid
   once, never renewed** (ADR 0012, decision 10). The Premium sheet already
   says so (`FeaturePolicy.durations`), `StoreEntitlementRepository` ends a
   purchase a year after the day it was paid (`Purchase.endsAt`), and
   Ajustes shows how long is left. The product is a prepaid plan on Google
   Play and a non-renewing subscription on the App Store (§A.1). Still to
   do: create them in both consoles, and replace the demo store that debug
   builds use until then (`DemoStoreClient`, see its TODO).
2. **Decided 2026-12-16.** Web checkout must work without registration,
   Google sign-in or a pre-payment email verification step. Offer linking
   later. The proposed recovery channel is the receipt email collected
   during Checkout (§A.5).
3. Do affiliates earn a commission (then revenue per affiliate is needed), or
   is counting their sales enough?
4. Android discounts: free licenses only, an app-chosen discount offer, or
   attribution only (§5)?
5. Do we tell the buyer what share of the price goes to the store? The stores
   are the seller: they charge the price with IVA included, pay the IVA and
   keep their commission (15% for small developers on both stores) before
   paying us. Showing that split in the app is information, but pairing it
   with "cheaper on the web" is steering, which Apple and Google restrict
   differently in each region. Recommendation: in the apps, a plain receipt
   (price, IVA included, paid through the store); the split, if anywhere, on
   the web. Prototypes of the Premium settings, the purchase flows and the
   three receipt levels: [Premium: settings and purchase flows](https://claude.ai/artifact/PBY8LPtx3cSqaHLj973hmU)
   (private until shared).
6. ~~Which purchase provider?~~ **Decided 2026-12-12: `in_app_purchase`,
   no RevenueCat** (§3, decision log). The list of valid affiliate codes will
   come from a loader `StoreEntitlementRepository` is given (it had one,
   `loadAffiliates`, until 2026-12-16): a list in each app at first, PostHog
   feature flags when a new school must need no release.

## Appendix A. Setting up `in_app_purchase` on iOS and Android

The alternative to RevenueCat on the two stores (§7 Q6): Flutter's own
plugin, which talks to StoreKit and Play Billing directly. It is free. Apple
and Google take the same commission either way, so the only saving is
RevenueCat's fee: nothing in a month under $2,500 of tracked revenue (about
216 sales at 9,99 €), 1% of that month's revenue above it. What it costs
instead is the work RevenueCat does: purchase checks, refunds, a web purchase
unlocking the phone, and revenue per affiliate.

Versions checked 2026-12-12:

| Package | Version | Notes |
| --- | --- | --- |
| `in_app_purchase` | 3.3.2 | Android (SDK 24+), iOS 13.0+, macOS. **No web.** |
| `in_app_purchase_storekit` | 0.4.17 | StoreKit 2 by default; StoreKit 1 only as the fallback below iOS 15. |
| `in_app_purchase_android` | 0.5.5 | Play Billing Library 9.1.0. Exposes `oneTimePurchaseOfferDetailsList` (since 0.5.0). |

### A.1 The product

- One product per app that gives a year of Premium and doesn't renew, with
  the same product ID on both stores: `premium` (§7 Q1). Neither store has a
  one-time product that ends, so it is a non-renewing subscription on the
  App Store and a subscription with a prepaid plan on Google Play. The app
  ends it a year after the day it was paid; the stores don't say
  (`in_app_purchase_client` README). The repository maps it to
  `Entitlement.premium`. Product IDs
  are stored user data: never renamed, and Apple never lets a deleted ID be
  used again.
- `pm_app` and `scs_preguntas` are separate store listings, so each has its
  own product and price.
- The price is set in each console, and the app only shows what the store
  returns (`StorePrice`).

### A.2 App Store (iOS)

Account and App Store Connect, once:

1. **iOS runner.** `pm_app` has no `ios/` folder yet: create it with
   `fvm flutter create --platforms=ios .` in `apps/pm_app`. Set the
   deployment target to iOS 15.0, as `scs_preguntas` already has, so StoreKit
   2 is always used and the StoreKit 1 fallback never runs.
2. **Small Business Program.** Enroll in the App Store Small Business
   Program. It is not automatic, and without it the EU commission is 26%
   instead of 15%.
3. **Paid Apps agreement.** In Business, sign the Paid Apps agreement and add
   the bank account and tax forms. Until it is active, the store returns no
   products.
4. **App record.** Create the app record with its bundle ID.
5. **The product.** In In-App Purchases, create a Non-Renewing Subscription
   with product ID `premium`, a price (Spain as the base country), availability, a Spanish
   display name and description, and a review screenshot of the paywall. The
   first in-app purchase is reviewed together with an app version, so submit
   them together.
6. **Capability.** In Xcode, add the In-App Purchase capability to the
   `Runner` target.

Testing:

- **Local.** A StoreKit configuration file (`Configuration.storekit`, synced
  from App Store Connect), selected under Scheme > Run > Options. It only
  works when the app is run from Xcode. Commit it next to the runner.
- **On a device and in TestFlight.** A sandbox tester (Users and Access >
  Sandbox). Signing in to any production Apple service with a sandbox account
  invalidates it for good.

Affiliate offer codes (§5):

- Create them under the product's offer codes.
- In the app, `presentCodeRedemptionSheet()` from
  `InAppPurchaseStoreKitPlatformAddition` shows Apple's own entry sheet. A
  redeemed code arrives on the purchase stream like a purchase.
- Test redemption early (see the forum thread in Sources).

App Review: the "Restaurar compras" button (§4) is required, and so is
Guideline 3.1.1 (§5, "To avoid").

### A.3 Play Store (Android)

Account and Play Console, once:

1. **Payments profile.** Set up the payments profile (merchant account) with
   bank and tax details.
2. **A build first.** Upload a signed AAB to the internal testing track. Play
   Console only allows in-app products once a build that uses billing is
   uploaded. The `BILLING` permission comes from the Billing Library's own
   manifest.
3. **The product.** In Monetize > Products > Subscriptions, create
   `premium` with one base plan of type "Prepaid", a billing period of one
   year, a price and no offers, and set it active. With an offer the client
   would show and sell only the first one it lists.
4. **Testers.**
   - Add the test Google accounts to Settings > License testing, so they pay
     with test cards.
   - Also add them to the internal testing track, and have them accept the
     opt-in link.

Testing:

- Billing only works in a build with the release application ID (for example
  `com.alestiago.preguntas_mercancias`), signed with the upload key, and
  installed by a licensed tester. An unsigned debug build cannot reach
  `BillingClient`.

Affiliate discount offers (§5, "App-chosen discount offer"):

- They are offers under the "buy" purchase option.
- **The plugin can't buy one** (checked 2026-12-12, `in_app_purchase_android`
  0.5.5). `oneTimePurchaseOfferDetailsList` gives each offer's price only, with
  no offer ID or token, and `offerToken` is set only for subscriptions. So
  with this plugin §7 Q4 is "free licenses" or "attribution only", unless the
  plugin adds it or we contribute it.

### A.4 The client

**Done (2026-12-12):** `InAppPurchaseClient` in `packages/clients/in_app_purchase_client`
implements `StoreClient`, and `StoreEntitlementRepository` in
`entitlement_repository` uses it. Their READMEs hold the details; what the plugin
turned out to do:

| Question | Answer |
| --- | --- |
| Restore | Not the plugin's `restorePurchases()`, which reports through the stream with no "done" event. On iOS, StoreKit 2's `Transaction.currentEntitlements`; on Android, `queryPastPurchases()`. Both return a list directly. |
| Is every purchase checked? | On iOS, updates and current entitlements are, but the plugin reports the purchase sheet's own result without StoreKit's check. The product and transaction IDs must match a verified current entitlement. The client uses its purchase date. On Android, the client checks the signature with the license key. |
| Refunds | Both lists leave refunded purchases out, so the start-up sync removes them. |
| Cancellations | Google Play reports a cancelled purchase without a product ID, so the repository answers the purchase in progress. |
| Finishing | Saved first, then finished. Play's acknowledgement result is dropped by the plugin; an unacknowledged purchase comes back at the next sync and is finished again. |

The risk of checks on the device stays: both stop a fake store, not a
modified app. For a cheap one-time product that is acceptable; C06's ADR
records it.

**Planned affiliates (C04).**
- Attribution: a PostHog purchase event with the affiliate, the product and
  the price, sent by the paywall's BLoC (a repository can't use another).
  Revenue per affiliate (§7 Q3) comes from those events and does not subtract
  refunds.
- The list of valid codes: a loader given to the repository (§7 Q6).

### A.5 Web guest checkout and recovery (C03)

**Comprar Premium → Stripe Checkout → Premium activo.** No registration
screen. A guest who dismisses every linking prompt keeps full access for
the entire paid term. Explain at checkout that the receipt email can be
used to recover the purchase. Ask for it only once, in Checkout.

The web development builds already restore a Firebase user or start a guest
session. The [web API](../services/api/README.md) implements session exchange,
checkout, webhook processing and recovery. Flutter integration and live provider
verification remain pending.

1. **Identify the buyer in the background.** Before opening payment,
   `SessionsService.Open` verifies the [Firebase ID token](https://firebase.google.com/docs/auth/admin/verify-id-tokens).
   `BillingService.CreateCheckout` uses that authenticated session. Persist a pending
   order with that owner, product and server-selected price. Associate it
   with the Stripe Checkout Session. If identity setup fails, offer a retry
   before taking payment. Keep studying available.
2. **Grant Premium once.** Verify the [Stripe webhook signature](https://docs.stripe.com/webhooks),
   check the order, amount, currency and paid status, then record the
   purchase once per payment. Keep the receipt address private. Preserve
   the original payment date and 365-day expiry across linking and recovery.
   The return page refreshes `GetEntitlements` and shows «Confirmando pago…»
   while pending. [Fulfillment](https://docs.stripe.com/checkout/fulfillment)
   must also work if the browser closes. Reconcile refunds and scope the
   local web cache to the current owner and product.
3. **Offer Google after payment.** Show «Premium activo» with «Vincular con
   Google» and «Ahora no». Keep the same option in Ajustes → Cuenta.
   Add `linkWithGoogle()` to the authentication repository and client.
   [Link Google to the current guest](https://firebase.google.com/docs/auth/web/account-linking)
   with `linkWithPopup` on web. Verify the UID stayed the same, then
   refresh access. Cancelling leaves the guest and purchase intact.
4. **Handle an existing Google account.** If the credential belongs to
   another UID, preserve the paid guest session. Require explicit consent
   and server-verified proof of both identities before transferring a
   purchase. Make the transfer atomic and safe to retry. If both users
   already have active Premium for the same product, preserve both grants
   for review. Never silently replace a paid guest with a different user.
5. **Recover without Google.** Offer «Restaurar compras» on the paywall
   and in Ajustes. If an unlinked guest loses the browser session, send a
   [short-lived, single-use code](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html)
   to the original Checkout address. Rate-limit requests and attempts,
   and give the same response whether a match exists or not. After proof
   and confirmation, reassign only the selected eligible purchase to the
   current verified guest. Invalidate the previous grant and outstanding
   codes. Never use an email match alone to authorize access or merge
   identities. Linked users can sign in with Google on another device.

**Release checks.** Test buying and skipping Google, reopening the same
browser, linking before or after a delayed webhook, Google cancellation
and account conflicts, recovery after clearing browser storage, expired
or replayed codes, duplicate events, refunds and logout on a shared device.
Each successful path must preserve the original expiry without a second
charge. Keep receipt addresses, tokens and recovery codes out of analytics.

## Sources

- [RevenueCat: Flutter SDK web support](https://www.revenuecat.com/blog/engineering/flutter-sdk-web-support/)
- [RevenueCat: Flutter installation](https://www.revenuecat.com/docs/getting-started/installation/flutter)
- [App Store Connect: offer codes for in-app purchases](https://developer.apple.com/help/app-store-connect/manage-in-app-purchases/create-offer-codes-for-in-app-purchases)
- [Apple Developer Forums: non-consumable offer code redemption fails](https://developer.apple.com/forums/thread/824524)
- [Play Billing: promo codes](https://developer.android.com/google/play/billing/promo)
- [Play Billing: purchase options and offers for one-time products](https://developer.android.com/google/play/billing/one-time-product-multi-purchase-options-offers)
- [Play Console Help: one-time products, purchase options and offers](https://support.google.com/googleplay/android-developer/answer/16430488?hl=en)
- [pub.dev: in_app_purchase](https://pub.dev/packages/in_app_purchase), [in_app_purchase_storekit](https://pub.dev/packages/in_app_purchase_storekit), [in_app_purchase_android changelog](https://pub.dev/packages/in_app_purchase_android/changelog)
- [in_app_purchase example: store setup](https://github.com/flutter/packages/blob/main/packages/in_app_purchase/in_app_purchase/example/README.md)
- [RevenueCat pricing](https://www.revenuecat.com/pricing)
