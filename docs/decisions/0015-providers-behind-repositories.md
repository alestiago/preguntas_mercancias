# ADR 0015: Providers behind repositories

- Status: Accepted
- Scope: `packages/ts/`, `services/api/` and `apps/admin/`: where the backend calls Stripe, email and Firebase Auth, and where the rules around those calls live
- Date: 2026-12-19

## Context

[ADR 0013](0013-backend-layers.md) moved every Firestore read behind the repositories but left the providers (Stripe, email) in the service layer. The endpoints then held the business flows that combine a provider with Firestore:

- CreateCheckout derived the order ID, created the order, decided "already paid", opened the Stripe checkout and attached it.
- StartRecovery searched Stripe for receipts, checked each purchase, checked that both accounts were guests through Firebase Auth, issued a code and emailed it. ConfirmRecovery repeated the guest checks.
- DeleteAccount ordered Firebase Auth and Firestore steps (disable, detach, delete).
- The webhook route chose the provider and turned each event into a repository call.
- The admin portal listed and looked up Firebase Auth users itself and joined them with each account's devices.

None of these flows had repository tests, only endpoint tests. Each new provider (App Store, Play Store) would have added more of them to the endpoints.

## Decision

The backend mirrors the apps' clients and repositories ([ADR 0011](0011-layers-and-repositories.md)):

| Layer | Where | Holds |
| --- | --- | --- |
| Client interfaces | [`user-repositories/src/clients.ts`](../../packages/ts/user-repositories/src/clients.ts) | `WebCheckout`, `PaymentNotifications`, `MailClient`, `AuthClient`, `AuthDirectoryClient` (read-only listing), in our terms |
| Client implementations | `packages/ts/clients/<name>-client` | One SDK each, translated to our terms, with no business rules: `@repasar/stripe-client`, `@repasar/smtp-client`. Firebase Auth is `FirebaseClient.auth`. |
| Repositories | `@repasar/user-repositories` | Every rule, including those that call a client: `BillingRepository` (offers, checkout, payment notifications), `RecoveryRepository` (receipt search, guest checks, mail), `AccountLifecycleRepository.deleteAccount`, `AccountDirectoryRepository` (the admin portal's account list and lookups) |
| Services | `services/api` | Authentication, authorization, input validation, mapping results to Connect codes, HTTP transport, and reading configuration to build the clients |

- Neither an API endpoint nor the admin portal calls a client. The API builds the clients in `runtime.ts` and passes them to repository constructors. `Runtime` keeps `auth` only for authentication: the guard's disabled and revocation check and `freshIdentity`. The admin portal builds its Firebase client and passes `auth` to `AccountDirectoryRepository`; it keeps only display wording, such as the name shown for a guest.
- Interfaces are split by capability, not by provider. Stripe implements `WebCheckout` and `PaymentNotifications`. An app store will implement `PaymentNotifications` and its own purchase verification, never a stub of `WebCheckout`.
- A repository calls a client outside any Firestore transaction, because transactions retry. Retries rely on idempotency keys: the order ID for a checkout.
- Repositories return outcomes (`{ status: "paid" }`, `"invalid"`, `"unconfigured"`), and the API maps them to Connect codes and HTTP statuses.
- The catalog (bank IDs and product names) moved to the repositories, since checkout names its line item from it.
- Repository tests use in-memory fakes of the clients ([`test/fakes.ts`](../../packages/ts/user-repositories/test/fakes.ts)) against the Firestore emulator. Each client package tests its translation over a stubbed SDK.

## Alternatives considered

- **Keep providers in the service layer (ADR 0013)**: rejected. The flows above were business rules without repository tests, and each provider would have added more.
- **One `PaymentService` per provider**: rejected. Stripe has a hosted checkout and receipt search, and the app stores have neither. One interface would force stubs.
- **Name them services**: rejected. Service already means a Connect service (`BillingService`), and the apps call SDK adapters clients.
- **Implementations inside the API**: rejected. A package per SDK keeps the SDK out of the API's dependencies (only the test fixtures use it) and gives each provider its own tests.

## Consequences

- A new provider is a new `packages/ts/clients/<name>-client` implementing the interfaces it supports, registered in `runtime.ts`. Its rules go in a repository.
- `RecoveryCodesRepository` (the former `RecoveryRepository`) and `OrdersRepository` remain the Firestore-only steps. The seed script and repository tests use them directly. The API uses `RecoveryRepository` and `BillingRepository`, which compose them.
- `detachAccount` is no longer public. A deletion that fails partway is retried with `deleteAccount(uid)`. Disabling an already disabled user and detaching again are both safe.
- Tests: `checkout reuses one order and checkout per request…`, `notifications are verified per provider…`, `recovery mails the receipt address…`, `recovery conceals misses…`, `deletion disables the account…` and `deletion changes nothing in Firestore when Firebase Auth cannot disable the account`, `the directory pages through Auth users…` and `lookups find one account by email or UID…` (repositories). The API's route tests still cover the same flows end to end with the real Stripe client over a stubbed SDK.

## Related code

- [`packages/ts/user-repositories/src/clients.ts`](../../packages/ts/user-repositories/src/clients.ts)
- [`packages/ts/user-repositories/src/billing/billing.ts`](../../packages/ts/user-repositories/src/billing/billing.ts)
- [`packages/ts/user-repositories/src/recovery/recovery.ts`](../../packages/ts/user-repositories/src/recovery/recovery.ts)
- [`packages/ts/user-repositories/src/accounts/account-lifecycle.ts`](../../packages/ts/user-repositories/src/accounts/account-lifecycle.ts)
- [`packages/ts/clients/stripe-client/src/index.ts`](../../packages/ts/clients/stripe-client/src/index.ts)
- [`packages/ts/clients/smtp-client/src/index.ts`](../../packages/ts/clients/smtp-client/src/index.ts)
- [`packages/ts/user-repositories/src/accounts/account-directory.ts`](../../packages/ts/user-repositories/src/accounts/account-directory.ts)
- [`services/api/src/platform/runtime.ts`](../../services/api/src/platform/runtime.ts)
- [`apps/admin/src/features/users/directory.ts`](../../apps/admin/src/features/users/directory.ts)
