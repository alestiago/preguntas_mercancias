# Repasar API

Fastify serves 13 unary Connect RPCs with [v1 Protobuf contracts](proto/repasar/api/services/), a [generated Dart client](client/dart/lib/repasar_api_client.dart), `GET /health` and `POST /webhooks/stripe`. The [shared repositories](../../packages/ts/README.md) own Firestore transactions. This service is separate from the staff portal.

## Local development

Use Node 24, pnpm 11, FVM, Java 21 and Firebase CLI. From the repository root, install dependencies and start the isolated demo project.

```sh
pnpm install --frozen-lockfile
fvm flutter pub get
firebase emulators:start --project demo-repasar --only auth,firestore --config firebase.emulators.json
```

In another terminal, run from the root.

```sh
cd services/api
pnpm run test:emulator
WEB_ORIGINS=http://localhost:5111,http://localhost:5112 pnpm run dev:emulator
```

To try payments against your Stripe sandbox, use [`backend.sh start --stripe`](../../tool/agent/README.md#stripe-sandbox) from the root instead.

The default listener is `127.0.0.1:8080`. Use the same hostname for the app and API during local browser testing, for example `localhost` on both ports. For a separate API origin, use `createHttpClient(credentials: "include")` from `package:connectrpc/web.dart`. Cookies always carry the Secure flag. The emulator script generates an ephemeral secret unless you supply one. Restarting invalidates outstanding replacement challenges and recovery codes.

## Client flow

Send `Connect-Protocol-Version: 1` on all RPCs. The browser origin must match the configured list. All timestamps in the contracts are Unix milliseconds.

| Service | Operations |
| --- | --- |
| [Sessions](proto/repasar/api/services/sessions/v1/service.proto) | `Open` exchanges a recently authenticated Firebase ID token for a session in the app's bank. `Replace` accepts one of the returned choices. `Current`, `List`, `Revoke` and `RecordActivity` require the session cookie and act within its bank. |
| [Billing](proto/repasar/api/services/billing/v1/service.proto) | `GetOffer` is public. `CreateCheckout` requires an active session. Send the app's bank and product `premium`. A bank without a configured offer answers `NOT_FOUND`. Generate one random UUID per checkout attempt and reuse it for retries. |
| [Entitlements](proto/repasar/api/services/entitlements/v1/service.proto) | `GetEntitlements` returns the current account's active Premium grant for the requested bank, or an empty list. An empty `bank_id` returns the grant of every bank, each with its `bank_id`. Refresh after Checkout while awaiting webhook confirmation. |
| [Recovery](proto/repasar/api/services/recovery/v1/service.proto) | An anonymous guest calls `StartRecovery` with the receipt email and bank. Keep the opaque request ID. `ConfirmRecovery` requires the same guest, the eight-digit code and explicit confirmation. |
| [Accounts](proto/repasar/api/services/accounts/v1/service.proto) | `TransferPurchase` requires consent and fresh proof for both accounts. `DeleteAccount` requires explicit confirmation and fresh proof for the current UID. |

Send `Authorization: Bearer <Firebase ID token>` for Open, Replace, TransferPurchase and DeleteAccount. Firebase sign-in must be within five minutes. A transfer uses the destination session and Authorization header plus `X-Repasar-Source-Token: Bearer <source Firebase ID token>`. If overlapping grants require review, both purchases remain unchanged.

Banks are the catalog in [catalog.ts](../../packages/ts/user-repositories/src/catalog.ts): `mercancias`, `scs_enfermero` and `scs_celador`, the apps' `QuestionBank.id`. One account serves every product, and the device limit applies to each product separately ([ADR 0014](../../docs/decisions/0014-one-backend-many-products.md)). Send the same `bank_id` to Open and Replace. The session cookie carries it.

Persist one random UUIDv4 per browser profile for the device key. Call Current to resume the 30-day session. On a two-device limit in the bank, show the supplied choices and call Replace with the same device and selected challenge within two minutes. Changes to the slot list invalidate old choices. Open rotates the cookie secret for an existing slot. Use a session handle from List to revoke another session or sign out the current device. Report meaningful use through RecordActivity. The repository throttles writes to one per five minutes.

## Configuration

Set these in the server process. Keep secrets out of the Flutter app, logs and source control.

| Variable | Value |
| --- | --- |
| `FIREBASE_PROJECT_ID` | Required outside the emulators. Use application default credentials with Firebase Auth administration and Firestore read/write permissions. |
| `API_SECRET` | 32 random bytes encoded as 64 hex digits, shared across instances. Used for replacement challenges and recovery codes. |
| `WEB_ORIGINS` | Comma-separated exact HTTPS origins without trailing slashes. Local emulators also allow loopback HTTP. Serve the web app and API on the same site. |
| `HOST`, `PORT` | Listener overrides. Set `HOST=0.0.0.0` for a container. |
| `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET` | Enable Stripe. Use test credentials locally. Missing Stripe configuration leaves offer, checkout and webhook delivery unavailable. |
| `PREMIUM_OFFERS` | Required with Stripe. JSON keyed by catalog bank: `{"mercancias": {"eurCents": 999, "successUrl": "https://…", "cancelUrl": "https://…"}}`. A positive integer price and fixed HTTPS destinations for each bank on sale (emulator mode also accepts `http://localhost`). Leave a bank out to keep it off sale. |
| `SMTP_URL`, `RECOVERY_FROM` | TLS SMTP connection and verified sender address for recovery. Recovery delivery also needs Stripe. |

Endpoints never call a provider. The runtime builds the clients ([`@repasar/stripe-client`](../../packages/ts/clients/stripe-client), [`@repasar/smtp-client`](../../packages/ts/clients/smtp-client) and Firebase Auth) and hands them to the repositories, which hold checkout, payment notifications, recovery and account deletion ([ADR 0015](../../docs/decisions/0015-providers-behind-repositories.md)). [`webhook.ts`](src/platform/payments/webhook.ts) serves `POST /webhooks/<provider>` and passes each delivery to `BillingRepository.receive`, then maps the outcome: 204 applied, 400 not authentic, 404 an unknown provider, 503 a known provider that is not configured, and 500 on failure so the provider retries. A new provider is a client package that joins `paymentNotifications` in the runtime.

Configure Stripe to send `checkout.session.completed`, `checkout.session.async_payment_succeeded` and `charge.refunded` to `/webhooks/stripe`. The server verifies the [original signed bytes](https://docs.stripe.com/webhooks/signature), checks the order, currency and total, and grants 365 days once per paid PaymentIntent. A full refund removes only that payment's grant. Delivery failures return non-success for retry. The return URL never grants access.

Recovery checks up to 100 recent completed Stripe sessions for the supplied email, selects an eligible unlinked or detached purchase, and sends only to the original receipt address. Responses conceal whether a receipt was found. The API limits recovery requests to ten per minute per IP per process. Configure shared rate limits and trusted proxy handling before scaling out. The stored challenge expires within ten minutes, allows five failures and enforces a one-minute issuance cooldown.

Deletion disables the Firebase user, clears session data, detaches financial records and deletes the Auth identity. These cross-service steps cannot commit together. If cleanup fails after disablement, retry `AccountLifecycleRepository.deleteAccount(uid)` from a trusted maintenance process. It is safe to repeat until the Auth identity is gone, which is its last step.

## Verification and generation

Run in `services/api`. The emulator suite uses local Auth and Firestore, signed Stripe fixtures, the real Stripe client over stubbed Checkout calls, and an in-memory mail client. It never sends payment or email requests to providers.

```sh
pnpm run codegen
pnpm run codegen:dart
pnpm run check
pnpm test
pnpm run test:emulator
pnpm run build
(cd client/dart && fvm dart analyze && fvm dart test)
```

Keep TypeScript and Dart outputs checked in. Run the built server with `pnpm start` in the workspace so its linked packages are available. Validate real provider configuration in staging before accepting payments.
