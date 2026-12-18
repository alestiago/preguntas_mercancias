# Account and billing persistence

The pnpm workspace includes the API, admin app and both shared packages. Each project keeps its lockfile. Use Node 24 and pnpm 11. The packages export erasable TypeScript directly.

- `@repasar/firebase-client` owns the Admin SDK, Firestore paths, timestamps and Zod schemas. The reader validates snapshots. The writer validates each document and is available within a transaction.
- `@repasar/user_repositories` coordinates sessions, orders, purchases and account recovery. Browser code uses only `@repasar/user_repositories/model`, which exposes the display model and limit.

## Session storage

| Path | Contents |
| --- | --- |
| `users/{uid}/devices/{deviceKey}` | One record per installation or browser profile. First use, last activity and the most recent explicit end reason survive sign-out. |
| `users/{uid}/sessionState/current` | Up to two slots with device key, session ID and expiry. All sign-ins for an account read this document before writing it. |

An unexpired slot marks a device active. Without one, the latest explicit end reason wins, otherwise the device has expired. Listing reads both collections at one snapshot. A new sign-in on an old device preserves first use and clears its end reason. Each device retains only its latest session state.

## Session operations

Construct `SessionDevicesRepository` with `firebaseClient(projectId).sessionDevices`. Supply the verified UID and server expiry. A device key identifies a browser profile or app installation. A session ID identifies one login generation. Neither grants access. The [API](../../services/api/README.md) binds a hashed cookie credential and Firebase authentication time to each web slot. Slots created without credentials by local sample tools cannot authorize API requests.

- `open(uid, key, info, expiresAtMillis)` reuses a current slot or creates one. At the limit, offer a choice of sessions and call `open` with the selected session ID as the fifth argument. A stale selection cannot evict a new session.
- Call `recordActivity(uid, sessionId)` for meaningful activity. Writes are limited to once every five minutes. Call `end(uid, sessionId, reason)` with `closed` or `revoked` to free the slot.
- `list(uid)` returns devices ordered by last activity, with millisecond timestamps and session state. Session IDs stay on the server.

## Purchases

Construct [PurchasesRepository](user_repositories/src/purchases.ts) with `firebaseClient(projectId).purchases`. The [Firestore store](firebase-client/src/purchases.ts) keeps one document at `purchases/{id}` per settled payment. The ID is the SHA-256 digest of the JSON pair `[provider, paymentRef]`, independent of the owner. Guest accounts use their anonymous Firebase UID.

- For standalone payments, call `recordVerified(payment)` only after a trusted handler verifies the provider event, payment status, order owner, bank, product, amount and currency. Use the stable payment reference across deliveries. Keep event IDs, purchase tokens, receipts and customer email out of this record.
- Supply `uid`, `provider` (`stripe`, `app_store` or `play_store`), `paymentRef`, `orderId` (nullable), `bankId`, `productId` (`premium`), `amountMinor`, three-letter uppercase `currency` and `paidAt` in Unix milliseconds. The repository derives the 365-day term from payment time. Matching retries return the stored result. Conflicting payment details or ownership are rejected.
- Call `recordFullRefund({provider, paymentRef}, refundedAt)` with a verified full refund time in Unix milliseconds. The first refund is retained. If the purchase is missing, retry reconciliation after payment delivery.
- `list(uid)` returns history newest first. `activePremium(uid, bankId)` returns the latest current, unrefunded purchase for that bank or `null`. Both omit provider payment references and order IDs.

## Orders and recovery

Pass `firebaseClient(projectId).billing` to the following repositories. They share a Firestore transaction across the affected stores. The [API](../../services/api/README.md) remains responsible for authorization, provider verification and email delivery. Keep external calls outside transaction callbacks.

### Stripe Checkout

1. Call [OrdersRepository](user_repositories/src/orders.ts) with `create({ id, uid, bankId, productId, amountMinor, currency })`. Generate the UUID and choose the offer on the server. Reuse the same UUID across retries.
2. Create the Checkout Session with that order ID and call `attachCheckout(id, checkoutRef)`. A unique reservation in `checkoutRefs/{sha256(checkoutRef)}` binds it to one document in `orders/{id}`.
3. After verifying the webhook and paid status, call `fulfill({ orderId, checkoutRef, paymentRef, paidAt, bankId, productId, amountMinor, currency })`. This is the write path for web orders. It checks the original offer and records both the purchase and paid order atomically. Replays preserve the current owner, expiry and refund state.

### Recovery

- Construct [RecoveryRepository](user_repositories/src/recovery.ts) with the billing stores and a shared random secret of at least 32 bytes kept outside Firestore. The server must verify that the buyer is an unlinked guest or the purchase is detached, and that the recipient controls the target guest session. Recheck on confirmation. Never accept these facts from the caller.
- Pass `{ purchaseId, ownerUid, targetUid, requestId }` to `issue`. The API creates an opaque request UUID for each recovery attempt. Send the returned eight digits only to the original receipt address. Keep the public response uniform and rate-limit requests at the API boundary. Only an HMAC and challenge metadata go into `recoveryCodes/{purchaseId}`. Reissue after one minute replaces the code.
- Call `confirm(request, code)` within ten minutes and before Premium expires. Five failed attempts exhaust a code. Confirmation consumes it and moves one eligible grant in the same transaction. An overlapping grant returns `review` and preserves both purchases.

### Account lifecycle

Use [AccountLifecycleRepository](user_repositories/src/account-lifecycle.ts) for `transferVerified(purchaseId, fromUid, toUid)` after validating both identities and consent. The order retains the original purchaser while the purchase tracks the current owner.

For account deletion, block new activity first. Call `detachAccount(uid)` to clear device history, session slots and recovery codes involving the account, and detach its orders and purchases. The original payment window survives. A delayed payment on a detached order stays unassigned. This step assumes one account's records fit in a Firestore transaction. Firebase Auth identity deletion is a separate API step.

## Verify

Start [the local emulators](../../apps/admin/README.md#probar-con-firebase-local) and run from the repository root.

```sh
pnpm --filter repasar-admin... run check
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8180 pnpm --filter repasar-admin... run test
pnpm --filter repasar-admin build
```

Repository integration tests use isolated random UIDs and skip when the Firestore emulator is absent.
