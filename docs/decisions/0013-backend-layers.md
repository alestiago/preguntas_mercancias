# ADR 0013: Backend layers

- Status: Accepted. Where providers live is superseded by [ADR 0015](0015-providers-behind-repositories.md).
- Scope: `packages/ts/`, `services/api/` and `apps/admin/`: how server code reaches Firestore and Firebase Auth
- Date: 2026-12-18

## Context

The backend grew in three steps: the Firestore stores (`@repasar/firebase-client`), the repositories that hold transactions and business rules (`@repasar/user-repositories`), and then the Connect API and the admin portal on top. By the time both consumers existed, the API read Firestore past the repositories in several places. The authentication interceptor and the session handlers filtered unexpired session slots themselves, written three times. Receipt recovery looked up orders and purchases directly and repeated the Premium eligibility rule by hand. Each such read is a business rule that the repositories' tests don't cover.

The stores also came as three factories (`sessionDevices`, `purchases`, `billing`) over overlapping collections. `billing` held the devices too, because deleting an account clears them in the same transaction.

## Decision

The backend mirrors the apps' layers ([ADR 0011](0011-layers-and-repositories.md)):

| Layer | Package | Holds |
| --- | --- | --- |
| Data | `@repasar/firebase-client` | Firebase Admin, Firestore paths, Zod schemas, one reader and writer per collection, and one `stores(db)` whose `runTransaction` spans every collection. No business rules. |
| Repository | `@repasar/user-repositories` | Transactions and rules: account sessions, orders, purchases, recovery and account lifecycle. Every repository takes the same `Stores`. |
| Service | `services/api`, `apps/admin` | Authorization, transport and display. Providers (Stripe, email) were here until [ADR 0015](0015-providers-behind-repositories.md) moved them behind the repositories. |

- Services reach Firestore only through repositories. `Runtime` exposes the repositories and Firebase Auth (`runtime.auth`), not the stores. When a service needs a read, add a repository method with a test.
- Rules used by more than one repository live once in the repositories package: Premium eligibility, transferability and overlap in `premium.ts`, and account kinds (`google`, `email`, `guest`) in `accounts/account-kind.ts`, which both recovery and the admin portal use.
- Browser code imports only `@repasar/user-repositories/model`.
- A deployed process gets its client from `projectClient`, which refuses emulator settings. Local tools use `emulatorClient`.

## Alternatives considered

- **Keep per-domain store factories**: rejected. Cross-collection transactions (account deletion, Checkout fulfillment, recovery) need one transaction over several stores anyway, and the subsets only added names.
- **Let the API read stores for simple lookups**: rejected. The lookups were where the rules had already been copied.

## Consequences

- `services/api/src` does not use `stores` or `firebase.` directly. Searching for them is the review check.
- Repository tests run against the Firestore emulator (`./tool/agent/verify_backend.sh`). `recovery finds the purchase behind a paid checkout…` covers the recovery lookups the API uses.
- The Firestore paths are unchanged (`users/{uid}/devices`, `users/{uid}/sessionState/current`, `purchases`, `orders`, `checkoutRefs`, `recoveryCodes`). [ADR 0014](0014-one-backend-many-products.md) later moved the slots to `users/{uid}/sessionState/{bankId}`.

## Related code

- [`packages/ts/firebase-client/src/stores.ts`](../../packages/ts/firebase-client/src/stores.ts)
- [`packages/ts/user-repositories/src/`](../../packages/ts/user-repositories/src/)
- [`services/api/src/platform/runtime.ts`](../../services/api/src/platform/runtime.ts)
- [`apps/admin/src/features/users/directory.ts`](../../apps/admin/src/features/users/directory.ts)
