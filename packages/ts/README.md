# Session devices

The pnpm workspace includes the API, admin app and both shared packages. Each project keeps its lockfile. Use Node 24 and pnpm 11. The packages export erasable TypeScript directly.

- `@repasar/firebase-client` owns the Admin SDK, Firestore paths, timestamps and Zod schemas. The reader validates snapshots. The writer validates each document and is available within a transaction.
- `@repasar/user_repositories` owns session admission, replacement, expiry, logout and activity. Browser code uses only `@repasar/user_repositories/model`, which exposes the display model and limit.

## Storage

| Path | Contents |
| --- | --- |
| `users/{uid}/devices/{deviceKey}` | One record per installation or browser profile. First use, last activity and the most recent explicit end reason survive sign-out. |
| `users/{uid}/sessionState/current` | Up to two slots with device key, session ID and expiry. All sign-ins for an account read this document before writing it. |

An unexpired slot marks a device active. Without one, the latest explicit end reason wins, otherwise the device has expired. Listing reads both collections at one snapshot. A new sign-in on an old device preserves first use and clears its end reason. Each device retains only its latest session state.

## Server use

Construct `SessionDevicesRepository` with `firebaseClient(projectId).sessionDevices`. Supply the verified UID and server expiry. A device key identifies a browser profile or app installation. A session ID identifies one login generation. Neither grants access. The future API must validate credentials and bind them to this UID and session before allowing any operation.

- `open(uid, key, info, expiresAtMillis)` reuses a current slot or creates one. At the limit, offer a choice of sessions and call `open` with the selected session ID as the last argument. A stale selection cannot evict a new session.
- Call `recordActivity(uid, sessionId)` for meaningful activity. Writes are limited to once every five minutes. Call `end(uid, sessionId, reason)` with `closed` or `revoked` to free the slot.
- `list(uid)` returns devices ordered by last activity, with millisecond timestamps and session state. Session IDs stay on the server.

## Verify

Start [the local emulators](../../apps/admin/README.md#probar-con-firebase-local) and run from the repository root.

```sh
pnpm --filter repasar-admin... run check
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8180 pnpm --filter repasar-admin... run test
pnpm --filter repasar-admin build
```

Repository integration tests use isolated random UIDs and skip when the Firestore emulator is absent.
