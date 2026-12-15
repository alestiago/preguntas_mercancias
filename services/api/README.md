# Repasar API

Local scaffold for a Fastify server and a generated Dart client. Each Connect
method accepts its own empty Protobuf request and returns its own empty
response. There is no authentication, storage, session enforcement or payment
processing. Keep the server local while these calls are stubs.

| Service | Methods |
| --- | --- |
| [SessionsService](proto/repasar/api/services/sessions/v1/service.proto) | Open, Replace, Current, List, Revoke |
| [EntitlementsService](proto/repasar/api/services/entitlements/v1/service.proto) | GetEntitlements |
| [BillingService](proto/repasar/api/services/billing/v1/service.proto) | GetOffer, CreateCheckout |

`GET /health` returns `{}`. `POST /webhooks/stripe` returns an empty HTTP 501
so Stripe cannot mistake a stub for successful delivery.

## Run locally

Use Node 24 and pnpm 11. Run these commands from `services/api`.

```sh
pnpm install --frozen-lockfile
pnpm dev
```

The server uses `127.0.0.1:8080` by default. Override `HOST` and `PORT` to
change the binding. Try an empty request from another terminal.

```sh
curl -sS http://127.0.0.1:8080/repasar.api.services.sessions.v1.SessionsService/Current \
  -H 'Content-Type: application/json' -H 'Connect-Protocol-Version: 1' -d '{}'
```

## Change an endpoint

Edit the method's messages in [proto](proto/) and its handler in
[src/services](src/services/). Register new services in [connect.ts](src/connect.ts).
Run `fvm flutter pub get` from the repository root before generating Dart.
From `services/api`, run the following checks.

```sh
pnpm run codegen
pnpm run codegen:dart
pnpm run check
pnpm test
pnpm run build
(cd client/dart && fvm dart analyze && fvm dart test)
```

Keep [TypeScript bindings](gen/) and [Dart bindings](client/dart/lib/gen/) in
sync with the contracts. Export new client types from
[repasar_api_client.dart](client/dart/lib/repasar_api_client.dart).
