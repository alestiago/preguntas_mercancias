# Agent tools

Scripts that make day-to-day work faster, written for coding agents and useful
to people too. CI uses the shared implementations under `tool/backend/` through the repository gate.

| Tool | What it does |
| --- | --- |
| `screenshots.sh` | Screenshot sets of every app; compare before and after a change |
| `web_screenshot.sh` | Builds an app for the web (`lib/main_development.dart` where there is one, so sign-in uses repaso-stg) and captures it in Chrome, optionally after clicks, hovers and typing (`--step`), printing page console errors |
| `capture_page.dart` | Drives Chrome through its DevTools protocol (used by `web_screenshot.sh`) |
| `new_package.sh` | Creates a workspace package. Use `--in repositories` for domain repositories and `--in clients` for SDK implementations (ADR 0011). Add `--flutter` for Flutter packages. |
| `prepare_illustration.py` | Turns a drawing on paper into an asset: removes the paper and its shadows, crops the empty space and scales it (to `build/illustrations/`) |

## Local backend

Use Node 24, pnpm 11, FVM, Python 3.9+, Firebase CLI and Java 21+. On macOS the tools can use Android Studio’s bundled JDK. Check the [machine profile](../../profiles/preguntas-mercancias.yaml) with `nido doctor profiles/preguntas-mercancias.yaml`. From the repository root, run `pnpm install --frozen-lockfile` and `fvm flutter pub get --enforce-lockfile` once.

| Tool | Purpose |
| --- | --- |
| `verify_backend.sh` | Run `fvm exec ./tool/verify.sh --only backend` including the Dart client, Buf, TypeScript, emulator tests and API and admin builds. |
| `backend.sh start` | Start Auth and Firestore, the API and the admin panel. Use `status`, `logs` or `stop` to manage them. |
| `backend.sh start --stripe` | The same, with the API on your Stripe sandbox and `stripe listen` forwarding its webhooks. See [Stripe sandbox](#stripe-sandbox). |
| `backend.sh checkout mercancias` | Buy Premium for a new guest in the sandbox: opens Checkout and waits until the webhook grants it. |
| `seed_backend.sh --scenario all` | Add isolated demo users with devices, purchases and a completed guest recovery. |
| `generate_api.sh` | Generate TypeScript and formatted Dart bindings. Use `--check` to report drift without updating either tree. |
| `new_rpc.sh accounts UpdateProfile` | Add a protected unary RPC to an existing v1 service, including its contract, handler, Dart export, generated code and test. |

```sh
./tool/agent/backend.sh start
./tool/agent/seed_backend.sh --scenario device-limit
./tool/agent/backend.sh status
./tool/agent/backend.sh logs
./tool/agent/backend.sh stop
./tool/agent/verify_backend.sh
```

Open [the admin panel](http://127.0.0.1:3000) and search by the printed UID. The [API health endpoint](http://127.0.0.1:8080/health) runs alongside it. The launcher uses local fake staff and disables external Stripe and SMTP calls unless you pass `--stripe`. Use the [API instructions](../../services/api/README.md) to test separate provider configuration.

### Stripe sandbox

`start --stripe` needs the Stripe CLI logged in to a sandbox (`stripe login`, checked by the machine profile) and that sandbox's secret key in `services/api/.env.local`, which Git ignores:

```sh
STRIPE_SECRET_KEY=sk_test_…
```

It refuses a live key, and a key from a different sandbox than the CLI's, since the webhooks would then never reach the API. It reads the webhook secret from the CLI and sets local prices (`LOCAL_PRICES` in [services.py](../backend/services.py)) with return URLs on `http://localhost:5111`. Add `PREMIUM_OFFERS=<json>` to the file to override them. Stop a backend started without `--stripe` first.

```sh
./tool/agent/backend.sh stop
./tool/agent/backend.sh start --stripe
./tool/agent/backend.sh checkout scs_celador
```

Pay with card `4242 4242 4242 4242`, any future date and any CVC. The order and grant appear in the admin panel under the printed guest UID. To test a refund, refund the payment in the sandbox Dashboard: the grant disappears.

The tools use `demo-repasar` on loopback ports 9099 (Auth) and 8180 (Firestore). They reuse an existing demo emulator pair and refuse conflicting listeners. Stop only affects services started by this checkout. State and logs live in `build/backend/`. Stopping tool-owned emulators discards their in-memory data. Verification starts temporary emulators if needed and runs the workspace test suites serially.

Seeding defaults to `device-limit` (two active sessions and one closed). Other scenarios are `active-premium`, `expired-premium`, `refunded-purchase`, `recovery` and `all`. Each execution adds new accounts. Recovery consumes a local code and prints both guest IDs. No receipt email is sent.

For a new RPC, use a unique PascalCase method name. Replace the generated unimplemented handler and its placeholder test, define the fields, then run `./tool/agent/generate_api.sh` and `./tool/agent/verify_backend.sh`. Commit both generated trees with the contract. The [repository gate](../verify.sh) also checks for drift when selecting the Dart API client.

## Improving them

You may edit these tools or add new ones whenever that makes a task easier or
faster. Keep them safe and dependable for the next person:

- **Prove it works** before relying on it: run it, including a case that must
  fail, and say so in the commit.
- **Never destructive.** Write to `build/` (ignored by git) or a temp folder.
  Guard every `rm` (`"${variable:?}"`). Don't touch tracked files unless that is
  the tool's job, like `new_package.sh`.
- **Plain dependencies**: bash 3.2 (the macOS default), git, FVM, Dart, python3.
  Dart scripts use only `dart:` libraries, so they run without `pub get`. A tool
  that needs more adds it to `profiles/preguntas-mercancias.yaml` (nido), as
  `prepare_illustration.py` does with Pillow, and says so when it is missing.
- **Document it**: a usage comment at the top, a row in the table above, and the
  skill if it changes how to run or look at an app.
- **Shared gate scripts stay in `tool/`** (`verify.sh`, `regen.sh`,
  `bootstrap.sh`): CI, nido and people call them, so change them with extra care.
