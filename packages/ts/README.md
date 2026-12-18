# Account and billing persistence

The pnpm workspace includes the API, admin app and both shared packages. Each project keeps its lockfile. Use Node 24 and pnpm 11. The packages export erasable TypeScript directly.

- `@repasar/firebase-client` owns the Admin SDK, Firestore paths, timestamps and Zod schemas. `firebaseClient(projectId)` returns `{ auth, stores }`. `stores.reader` reads any collection, `stores.read` reads at one snapshot, and `stores.runTransaction` passes readers and writers for every collection to one transaction. Readers validate snapshots. Writers validate each document and exist only inside a transaction. Deployed processes use `projectClient`, which refuses emulator settings. Local tools use `emulatorClient`.
- `@repasar/user-repositories` holds transactions and business rules for account sessions, orders, purchases, recovery and the account lifecycle. Every repository takes the same `stores`. Browser code uses only `@repasar/user-repositories/model`, which exposes the display model, account kinds and the session limit.

The API and admin portal reach Firestore only through the repositories ([ADR 0013](../../docs/decisions/0013-backend-layers.md)). An *account session* is one sign-in on one device, unrelated to practice sessions in the apps.

## Account session storage

| Path | Contents |
| --- | --- |
| `users/{uid}/devices/{deviceKey}` | One record per installation or browser profile in one product, with its `bankId`. First use, last activity and the most recent explicit end reason survive sign-out. |
| `users/{uid}/sessionState/{bankId}` | Up to two slots for one product, with device key, session ID and expiry. All sign-ins for an account in that product read this document before writing it. |

The device limit applies to each product separately ([ADR 0014](../../docs/decisions/0014-one-backend-many-products.md)). A device key belongs to one product: opening it in another is an error.

An unexpired slot marks a device active. Without one, the latest explicit end reason wins, otherwise the device has expired. Listing reads both collections at one snapshot. A new sign-in on an old device preserves first use and clears its end reason. Each device retains only its latest session state.

## Account session operations

Construct [AccountSessionsRepository](user-repositories/src/account-sessions.ts) with `firebaseClient(projectId).stores`. Supply the verified UID and server expiry. A device key identifies a browser profile or app installation. A session ID identifies one login generation. Neither grants access. The [API](../../services/api/README.md) binds a hashed cookie credential and Firebase authentication time to each web slot. Slots created without credentials by local sample tools cannot authorize API requests.

- `open({ uid, bankId, deviceKey, device, expiresAt, credential })` reuses this device's slot or creates one. At the limit it returns `candidates` with each active session's device name and last activity. Offer the choice, then call `replace` with the same request plus the chosen `sessionId` and the `expectedSessionIds` that were shown. A stale selection cannot evict a new session.
- `activeSessions(uid, bankId)` returns the product's unexpired slots, including session IDs, for server-side authentication.
- Call `recordActivity(uid, bankId, sessionId)` for meaningful activity. Writes are limited to once every five minutes. Call `end(uid, bankId, sessionId, reason)` with `closed` or `revoked` to free the slot.
- `list(uid, bankId?)` returns one product's devices, or every product's without `bankId`, ordered by last activity, with `bankId`, millisecond timestamps and session state. Session IDs stay on the server.

## Purchases

Construct [PurchasesRepository](user-repositories/src/purchases.ts) with `firebaseClient(projectId).stores`. The [Firestore store](firebase-client/src/purchases.ts) keeps one document at `purchases/{id}` per settled payment. The ID is the SHA-256 digest of the JSON pair `[provider, paymentRef]`, independent of the owner. Guest accounts use their anonymous Firebase UID.

- For standalone payments, call `recordVerified(payment)` only after a trusted handler verifies the provider event, payment status, order owner, bank, product, amount and currency. Use the stable payment reference across deliveries. Keep event IDs, purchase tokens, receipts and customer email out of this record.
- Supply `uid`, `provider` (`stripe`, `app_store` or `play_store`), `paymentRef`, `orderId` (nullable), `bankId`, `productId` (`premium`), `amountMinor`, three-letter uppercase `currency` and `paidAt` in Unix milliseconds. The repository derives the 365-day term from payment time. Matching retries return the stored result. Conflicting payment details or ownership are rejected.
- Call `recordFullRefund({provider, paymentRef}, refundedAt)` with a verified full refund time in Unix milliseconds. The first refund is retained. If the purchase is missing, retry reconciliation after payment delivery.
- `list(uid)` returns history newest first. `activePremium(uid, bankId)` returns the latest current, unrefunded purchase for that bank or `null`. `activePremiums(uid, bankId?)` returns that purchase for every bank, ordered by bank. All omit provider payment references and order IDs.

## Orders and recovery

Pass `firebaseClient(projectId).stores` to the following repositories. Each operation shares one Firestore transaction across the affected collections. The Premium rules they share (term, eligibility, overlapping grants) live in [premium.ts](user-repositories/src/premium.ts). The [API](../../services/api/README.md) remains responsible for authorization, provider verification and email delivery. Keep external calls outside transaction callbacks.

### Stripe Checkout

1. Call [OrdersRepository](user-repositories/src/orders.ts) with `create({ id, uid, bankId, productId, amountMinor, currency })`. Generate the UUID and choose the offer on the server. Reuse the same UUID across retries.
2. Create the Checkout Session with that order ID and call `attachCheckout(id, checkoutRef)`. A unique reservation in `checkoutRefs/{sha256(checkoutRef)}` binds it to one document in `orders/{id}`.
3. After verifying the webhook and paid status, call `fulfill({ orderId, checkoutRef, paymentRef, paidAt, bankId, productId, amountMinor, currency })`. This is the write path for web orders. It checks the original offer and records both the purchase and paid order atomically. Replays preserve the current owner, expiry and refund state.

### Recovery

- Construct [RecoveryRepository](user-repositories/src/recovery.ts) with the stores and a shared random secret of at least 32 bytes kept outside Firestore. The server must verify that the buyer is an unlinked guest or the purchase is detached, and that the recipient controls the target guest session. Recheck on confirmation. Never accept these facts from the caller.
- Pass `{ purchaseId, ownerUid, targetUid, requestId }` to `issue`. The API creates an opaque request UUID for each recovery attempt. Send the returned eight digits only to the original receipt address. Keep the public response uniform and rate-limit requests at the API boundary. Only an HMAC and challenge metadata go into `recoveryCodes/{purchaseId}`. Reissue after one minute replaces the code.
- `recoverable(checkoutRef, bankId, targetUid)` returns the current owner of the eligible purchase behind a paid Checkout Session, and `request(requestId)` the request a challenge was issued for. The API uses them instead of reading orders and codes.
- Call `confirm(request, code)` within ten minutes and before Premium expires. Five failed attempts exhaust a code. Confirmation consumes it and moves one eligible grant in the same transaction. An overlapping grant returns `review` and preserves both purchases.

### Account lifecycle

Use [AccountLifecycleRepository](user-repositories/src/account-lifecycle.ts) for `transferVerified(purchaseId, fromUid, toUid)` after validating both identities and consent. The order retains the original purchaser while the purchase tracks the current owner.

For account deletion, block new activity first. Call `detachAccount(uid)` to clear device history, session slots and recovery codes involving the account, and detach its orders and purchases. The original payment window survives. A delayed payment on a detached order stays unassigned. This step assumes one account's records fit in a Firestore transaction. Firebase Auth identity deletion is a separate API step.

## Verify

Start [the local emulators](../../apps/admin/README.md#probar-con-firebase-local) and run from the repository root.

```sh
pnpm --filter repasar-admin... run check
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8180 pnpm --filter repasar-admin... run test
pnpm --filter repasar-admin build
```

Repository integration tests use isolated random UIDs and skip when the Firestore emulator is absent.

For sample accounts, run `./tool/agent/seed_backend.sh --scenario all` with the emulators running. The [seed script](user-repositories/scripts/seed.ts) writes devices, purchases and a recovery through the repositories.
