# Account and billing persistence

The pnpm workspace includes the API, admin app, the shared packages and the client packages in `clients/`. Each project keeps its lockfile. Use Node 24 and pnpm 11. The packages export erasable TypeScript directly.

- `@repasar/ts-kit` ([`kit/`](kit/src/index.ts)) holds generic helpers that know nothing about accounts or billing: durations (`minute`, `day`), `Clock`, `unique`, and in `@repasar/ts-kit/node` hashing, HMAC, constant-time comparison and random digits. `@repasar/ts-kit/testing` has `FakeClock`. The root export is browser-safe.
- `@repasar/firebase-client` owns the Admin SDK, Firestore paths, timestamps and Zod schemas. `firebaseClient(projectId)` returns `{ auth, stores }`. `stores.reader` reads any collection, `stores.read` reads at one snapshot, and `stores.runTransaction` passes readers and writers for every collection to one transaction. Readers validate snapshots. Writers validate each document and exist only inside a transaction. Deployed processes use `projectClient`, which refuses emulator settings. Local tools use `emulatorClient`.
- `@repasar/user-repositories` holds transactions and business rules for account sessions, orders, purchases, billing, recovery and the account lifecycle, and the catalog of banks. Every repository takes the same `stores` and an optional `Clock`. The sources are grouped by domain in `accounts/`, `billing/` and `recovery/`. Rules that need a provider take a client through the interfaces in [clients.ts](user-repositories/src/clients.ts). Browser code uses only `@repasar/user-repositories/model`, which exposes the display model, account kinds and the session limit.
- `clients/<name>-client` packages implement those interfaces, one SDK each, with no business rules: [`@repasar/stripe-client`](clients/stripe-client/src/index.ts) (`WebCheckout`, `PaymentNotifications`) and [`@repasar/smtp-client`](clients/smtp-client/src/index.ts) (`MailClient`). `FirebaseClient.auth` satisfies `AuthClient`.

The API and admin portal reach Firestore only through the repositories ([ADR 0013](../../docs/decisions/0013-backend-layers.md)), and API endpoints reach providers only through them too ([ADR 0015](../../docs/decisions/0015-providers-behind-repositories.md)). An *account session* is one sign-in on one device, unrelated to practice sessions in the apps.

## Account session storage

| Path | Contents |
| --- | --- |
| `users/{uid}/devices/{deviceKey}` | One record per installation or browser profile in one product, with its `bankId`. First use, last activity and the most recent explicit end reason survive sign-out. |
| `users/{uid}/sessionState/{bankId}` | Up to two slots for one product, with device key, session ID and expiry. All sign-ins for an account in that product read this document before writing it. |

The device limit applies to each product separately ([ADR 0014](../../docs/decisions/0014-one-backend-many-products.md)). A device key belongs to one product: opening it in another is an error.

An unexpired slot marks a device active. Without one, the latest explicit end reason wins, otherwise the device has expired. Listing reads both collections at one snapshot. A new sign-in on an old device preserves first use and clears its end reason. Each device retains only its latest session state.

## Account session operations

Construct [AccountSessionsRepository](user-repositories/src/accounts/account-sessions.ts) with `firebaseClient(projectId).stores`. Supply the verified UID and server expiry. A device key identifies a browser profile or app installation. A session ID identifies one login generation. Neither grants access. The [API](../../services/api/README.md) binds a hashed cookie credential and Firebase authentication time to each web slot. Slots created without credentials by local sample tools cannot authorize API requests.

- `open({ uid, bankId, deviceKey, device, expiresAt, credential })` reuses this device's slot or creates one. At the limit it returns `candidates` with each active session's device name and last activity. Offer the choice, then call `replace` with the same request plus the chosen `sessionId` and the `expectedSessionIds` that were shown. A stale selection cannot evict a new session.
- `activeSessions(uid, bankId)` returns the product's unexpired slots, including session IDs, for server-side authentication.
- Call `recordActivity(uid, bankId, sessionId)` for meaningful activity. Writes are limited to once every five minutes. Call `end(uid, bankId, sessionId, reason)` with `closed` or `revoked` to free the slot. It returns `ended`, or `inactive` when the session had already ended or expired.
- `list(uid, bankId?)` returns one product's devices, or every product's without `bankId`, ordered by last activity, with `bankId`, millisecond timestamps and session state. Session IDs stay on the server.

## Account directory

The admin portal lists accounts through [AccountDirectoryRepository](user-repositories/src/accounts/account-directory.ts), constructed with the stores and `FirebaseClient.auth`. It is read-only. `list({ cursor, size })` returns one page of Firebase Auth users in Auth order, each with its kind, creation time and every product's devices, and `next` for the following page. `find(query)` looks one up by email, or by UID when the query has no `@`. `get(uid)` returns one account or `null`, also for a malformed UID. The portal chooses what to display, such as "Invitado" for an account without a name or email.

## Purchases

Construct [PurchasesRepository](user-repositories/src/billing/purchases.ts) with `firebaseClient(projectId).stores`. The [Firestore store](firebase-client/src/purchases.ts) keeps one document at `purchases/{id}` per settled payment. The ID is the SHA-256 digest of the JSON pair `[provider, paymentRef]`, independent of the owner. Guest accounts use their anonymous Firebase UID.

- For standalone payments, call `recordVerified(payment)` only after a trusted handler verifies the provider event, payment status, order owner, bank, product, amount and currency. Use the stable payment reference across deliveries. Keep event IDs, purchase tokens, receipts and customer email out of this record.
- Supply `uid`, `provider` (`stripe`, `app_store` or `play_store`), `paymentRef`, `orderId` (nullable), `bankId`, `productId` (`premium`), `amountMinor`, three-letter uppercase `currency` and `paidAt` in Unix milliseconds. The repository derives the 365-day term from payment time. Matching retries return the stored result. Conflicting payment details or ownership are rejected.
- Call `recordFullRefund({provider, paymentRef}, refundedAt)` with a verified full refund time in Unix milliseconds. The first refund is retained. If the purchase is missing, retry reconciliation after payment delivery.
- `list(uid)` returns history newest first. `activePremium(uid, bankId)` returns the latest current, unrefunded purchase for that bank or `null`. `activePremiums(uid, bankId?)` returns that purchase for every bank, ordered by bank. All omit provider payment references and order IDs.

## Orders and recovery

Pass `firebaseClient(projectId).stores` to the following repositories. Each Firestore step shares one transaction across the affected collections. The Premium rules they share (term, eligibility, overlapping grants) live in [premium.ts](user-repositories/src/premium.ts). The [API](../../services/api/README.md) remains responsible for authentication and authorization. Repositories call clients only outside transaction callbacks, because transactions retry.

### Billing

Construct [BillingRepository](user-repositories/src/billing/billing.ts) with the stores, `{ webCheckout, notifications }` and the `WebPrices`: each catalog bank's price and checkout return URLs. Without `webCheckout`, `available` is false and nothing is on sale.

- `offer(bankId, productId)` returns the price and term of a catalog bank listed in the prices, or `null`.
- `checkout({ uid, requestId, bankId, productId })` derives the order ID from the caller and their retry UUID with `orderId({ uid, requestId })` of `@repasar/firebase-client`, the SHA-256 digest of the JSON pair `[uid, requestId]`, so retries reuse one order and one checkout. It returns `open` with the URL, `not-on-sale`, `paid` or `closed`.
- `receive(provider, body, headers)` verifies a delivery with that provider's `PaymentNotifications` and settles a payment or a full refund. It returns `applied`, `rejected` (not authentic), `unconfigured` or `unknown-provider`, and throws so the provider retries, including a refund that arrives before its payment.

It runs these steps of [OrdersRepository](user-repositories/src/billing/orders.ts), which seeds and tests also call directly:

1. `create({ id, uid, bankId, productId, amountMinor, currency })` reuses the order for a retried ID. Derive `id` with `orderId`.
2. `attachCheckout(id, checkoutRef)` binds the checkout to one order through a unique reservation in `checkoutRefs/{sha256(checkoutRef)}`.
3. `fulfill({ orderId, checkoutRef, paymentRef, paidAt, bankId, productId, amountMinor, currency })` is the write path for web orders. It checks the original offer and records both the purchase and paid order atomically. Replays preserve the current owner, expiry and refund state.

### Recovery

Construct [RecoveryRepository](user-repositories/src/recovery/recovery.ts) with the stores, a shared random secret of at least 32 bytes kept outside Firestore, and `{ auth, webCheckout, mail }`. Without `webCheckout` or `mail`, `available` is false.

- `start({ targetUid, email, bankId })` checks that the target is a guest, asks `webCheckout` for paid checkouts with that receipt address, picks an eligible purchase whose owner is a guest or detached, and mails an eight-digit code to the original receipt address. It returns a new request ID whether or not it sent anything, and hides delivery failures, so the answer never reveals a purchase.
- `confirm({ requestId, targetUid, code })` re-checks both accounts, then consumes the code. It returns `recovered`, `review` (an overlapping grant, both purchases unchanged) or `invalid`.

The challenges themselves are [RecoveryCodesRepository](user-repositories/src/recovery/recovery-codes.ts), which trusts the identities it is given. Only an HMAC and challenge metadata go into `recoveryCodes/{purchaseId}`. A code is valid for ten minutes and before Premium expires, five failed attempts exhaust it, and reissue waits one minute. Keep rate limits at the API boundary.

### Account lifecycle

Use [AccountLifecycleRepository](user-repositories/src/accounts/account-lifecycle.ts) for `transferVerified(purchaseId, fromUid, toUid)` after validating both identities and consent. The order retains the original purchaser while the purchase tracks the current owner.

Construct it with the stores and `FirebaseClient.auth`. `deleteAccount(uid)`, after the caller verified a fresh sign-in, disables the Firebase user, then clears device history, session slots and recovery codes involving the account and detaches its orders and purchases, then deletes the Firebase user. The original payment window survives. A delayed payment on a detached order stays unassigned. The Firestore step assumes one account's records fit in a transaction.

## Verify

Start [the local emulators](../../apps/admin/README.md#probar-con-firebase-local) and run from the repository root.

```sh
pnpm -r run check
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8180 pnpm --workspace-concurrency=1 -r run test
pnpm --filter repasar-admin build
```

Repository integration tests use isolated random UIDs and skip when the Firestore emulator is absent.

For sample accounts, run `./tool/agent/seed_backend.sh --scenario all` with the emulators running. The [seed script](user-repositories/scripts/seed.ts) writes devices, purchases and a recovery through the Firestore-only repositories.
