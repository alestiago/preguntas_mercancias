# ADR 0014: One backend for every product

- Status: Accepted
- Scope: `services/api/`, `packages/ts/` and `packages/clients/repasar_client`: how purchases, offers and device limits relate to the products (question banks)
- Date: 2026-12-18

## Context

Every app (`pm_app`, `scs_preguntas`, `scs_celador`) signs in against the same Firebase projects, so one person has one account across products and may buy Premium in several of them ([ADR 0007](0007-one-app-many-products.md) covers the client side). Purchases and entitlements were already scoped by bank. Everything else assumed a single product:

- Billing and recovery accepted only `mercancias`. One `PREMIUM_EUR_CENTS` price and one pair of Checkout return URLs served every bank, and the Stripe line item was always named "Repasar Mercancías".
- The device limit (two sessions) applied to the whole account. A device key is stored per installation or browser profile. So a phone with two of our apps used both slots, and the person's laptop then hit the limit.

## Decision

- **Catalog.** [`catalog.ts`](../../packages/ts/user-repositories/src/catalog.ts) lists every bank the API serves, keyed by the app's `QuestionBank.id` (`mercancias`, `scs_enfermero`, `scs_celador`), with its product name. Open, Replace, GetOffer, CreateCheckout and StartRecovery reject any other bank. Bank IDs are stored user data and are never renamed.
- **Offers.** `PREMIUM_OFFERS` is JSON configuration keyed by catalog bank: `{"<bank>": {"eurCents", "successUrl", "cancelUrl"}}`. The API parses it into the `WebPrices` that `BillingRepository` takes. A catalog bank without an entry is not on sale: GetOffer and CreateCheckout answer `NOT_FOUND`. Checkout names the line item after the catalog entry.
- **Device limits are per product.** Each account has `accountSessionLimit` (2) active sessions in each product. Open and Replace take a `bank_id`. Slots live in `users/{uid}/sessionState/{bankId}`. Device history stays in `users/{uid}/devices`, and each device carries its `bankId`. The API derives the device document from the bank and the client's device key, so one installation that serves two products holds a separate device in each. A device never moves between products.
- **A session belongs to one product.** The cookie is `base64url(uid).bankId.secret`. Current, List, Revoke and RecordActivity act within that product. `Session.bank_id` reports it, and `RepasarAccountSessionClient` rejects a session for another bank.
- **Account-wide calls stay account-wide.** GetEntitlements, CreateCheckout, recovery, TransferPurchase and DeleteAccount accept a session of any product. GetEntitlements with an empty `bank_id` returns the latest active grant for every bank, each with its `bank_id`. Deleting an account clears every product's slots.

## Alternatives considered

- **One limit for the whole account**: rejected. Apps on one phone cannot share a device key without app groups or shared storage, which Android doesn't offer between apps. A shared limit would therefore count one phone several times.
- **Raise the account limit with each product owned**: rejected. Owning Premium in one product would still give extra devices in the others, and the limit would change when a purchase expires.
- **Restrict GetEntitlements and CreateCheckout to the session's product**: rejected. Each app only asks for its own bank, and premium is unlocked on the device. A client modified to ask for another bank could unlock premium locally anyway. Requiring a match would only block the cross-product view.
- **One cookie name per product**: not needed. Each app keeps its own cookie jar on mobile, and each web app is served from its own site ([services/api/README.md](../../services/api/README.md)).

## Consequences

- A new product needs a catalog entry. Selling it also needs a `PREMIUM_OFFERS` entry. Its app passes its bank ID to `RepasarAccountSessionClient`, `RepasarStoreClient` and `RepasarPurchaseOwnershipClient`.
- No deployed data used the old single-product paths (`sessionState/current`, devices without `bankId`), so there is no migration. Once the API is deployed, changing these paths needs one.
- Tests: `each product has its own device limit, devices and checkout` (API), `each product has its own limit, and a device stays in its product` (sessions repository), `one account holds Premium in several banks…` (purchases repository) and `a session for another product is an invalid response` (Dart client).

## Related code

- [`packages/ts/user-repositories/src/catalog.ts`](../../packages/ts/user-repositories/src/catalog.ts)
- [`packages/ts/user-repositories/src/billing/billing.ts`](../../packages/ts/user-repositories/src/billing/billing.ts)
- [`services/api/src/platform/payments/offers.ts`](../../services/api/src/platform/payments/web-prices.ts)
- [`packages/ts/clients/stripe-client/src/index.ts`](../../packages/ts/clients/stripe-client/src/index.ts)
- [`services/api/src/services/sessions/service.ts`](../../services/api/src/services/sessions/service.ts)
- [`packages/ts/firebase-client/src/account-sessions.ts`](../../packages/ts/firebase-client/src/account-sessions.ts)
- [`packages/ts/user-repositories/src/accounts/account-sessions.ts`](../../packages/ts/user-repositories/src/accounts/account-sessions.ts)
- [`packages/clients/repasar_client/lib/src/repasar_account_session_client.dart`](../../packages/clients/repasar_client/lib/src/repasar_account_session_client.dart)
