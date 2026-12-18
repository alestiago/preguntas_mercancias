# Preguntas Mercancías

Offline Flutter applications for studying official question banks. The first one
is for the Spanish mercancías exam. They support ordinary practice, pending-question practice, review retries, a
30-question simulacro, answer history, and local settings. Spanish is currently
the only application locale.

## Supported development targets

The supported app targets are Android and web, and the repository contains
runners for both. `scs_preguntas` also has an iOS runner, for TestFlight (see
[its README](apps/scs_preguntas/README.md#ios-and-testflight)). Desktop runners
are not checked in and are not supported. The quality gate tests shared Flutter code; it does not
produce signed release artifacts.

The required toolchain is:

- Flutter 3.47.4, pinned in [`.fvmrc`](.fvmrc)
- Dart 3.12.2 or newer within that Flutter release
- FVM is recommended; an equivalent Flutter 3.47.4 installation on `PATH` also
  works

### Check your machine (macOS)

[`profiles/preguntas-mercancias.yaml`](profiles/preguntas-mercancias.yaml) is a
[nido](https://github.com/alestiago/nido) profile listing everything the
repository needs: command-line tools, the pinned Flutter SDK, package
dependencies, the Android SDK, Chrome and the VS Code extensions. From the
repository root:

```sh
nido doctor profiles/preguntas-mercancias.yaml    # check; changes nothing
nido install profiles/preguntas-mercancias.yaml   # install what is missing
```

Use the path, not the bare name: nido looks names up in your personal profiles
directory. nido is optional; without it, follow the steps below.

## Run the app

Install the pinned SDK and resolve the app dependencies. Use
`apps/scs_preguntas` for the nursing app:

```sh
fvm install
cd apps/pm_app
fvm flutter pub get --enforce-lockfile
```

Run the web application with the development Firebase project:

```sh
fvm flutter run -d chrome --web-hostname=localhost --web-port=5111 \
  -t lib/main_development.dart
```

Or start an Android emulator or connect a device, then run:

```sh
fvm flutter run -t lib/main_development.dart
```

These runs send no analytics. Release builds pass the PostHog project token
with `--dart-define-from-file=../../config/posthog.json` (see
[`posthog_analytics_client`](packages/clients/posthog_analytics_client/README.md)).

### Firebase projects

Mercancías and Enfermería sign in with Firebase. Each app's entry point
chooses the project:

| Entry point | Firebase project | Settings |
| --- | --- | --- |
| `lib/main_development.dart` | `repaso-stg` | `lib/firebase_options_development.dart` |
| `lib/main.dart` (releases) | `repaso-prod-9dcc3` | `lib/firebase_options_production.dart` |

Use the development entry point day to day: every fresh install or browser
profile starts a real guest session in its project. The VS Code launch
configurations name their project, for example **pm_app (Chrome,
repaso-stg)**. Serve the web app on `localhost`, which the projects
authorize, not `127.0.0.1`.

Open **Ajustes → Cuenta** to check the restored account or guest session.
**Cerrar sesión** returns a signed-in learner to a new guest session. If
Firebase is unreachable, the app starts without an account and hides
Cuenta.

Both projects register each app for Android, iOS (Enfermería only:
Mercancías has no iOS runner) and the web, which the apps share. After
changing a project's apps, regenerate the settings, signed in to the
Firebase CLI from the [nido profile](profiles/preguntas-mercancias.yaml):

```sh
fvm exec ./tool/configure_firebase.sh
```

See the [Firebase client guide](packages/clients/firebase_authentication_client/README.md)
for the sign-in providers and what native sign-in still needs.

Each web runner depends on `web/sqlite3.wasm` and `web/drift_worker.js`. Keep
both files available when changing web hosting or build output. Every app must
ship the same copies; the gate checks it.

## Repository map

| Path | Responsibility |
| --- | --- |
| [`apps/pm_app/`](apps/pm_app/) | The mercancías app: configuration, brand, art, and Android and web runners |
| [`apps/scs_preguntas/`](apps/scs_preguntas/) | The SCS nursing app: configuration, brand, and Android, iOS and web runners |
| [`packages/quiz_app/`](packages/quiz_app/) | What every app shares: UI, feature state, navigation, localization, and composition |
| [`widgetbook/`](widgetbook/) | Web component catalog of `ui_kit` components and app widgets |
| [`packages/quiz_questions/`](packages/quiz_questions/) | Pure Dart question domain, glossary, exam rules, JSON codecs and the bank loader |
| [`packages/question_tooling/quiz_question_compiler/`](packages/question_tooling/quiz_question_compiler/) | Compiles banks from their text sources into JSON; for bank tools and tests only |
| [`packages/question_tooling/quiz_question_analysis/`](packages/question_tooling/quiz_question_analysis/) | Measures patterns in a bank (answer length, meta options, cited laws…) into a report of study tips; for bank tools only |
| [`packages/questions_bank/transporte_mercancias_questions_bank/`](packages/questions_bank/transporte_mercancias_questions_bank/) | Mercancías questions: sources, compiled assets, and manifest |
| [`packages/questions_bank/scs_enfermero_questions_bank/`](packages/questions_bank/scs_enfermero_questions_bank/) | SCS nursing questions: sources, compiled assets, and manifest |
| [`packages/questions_bank/scs_celador_questions_bank/`](packages/questions_bank/scs_celador_questions_bank/) | SCS hospital porter questions: sources, compiled assets, and manifest |
| [`packages/ui_kit/`](packages/ui_kit/) | Design system: theme and generic components |
| [`packages/dart_kit/`](packages/dart_kit/), [`packages/flutter_kit/`](packages/flutter_kit/) | Generic utilities that know nothing about quizzes: pure Dart (`AsyncState`, future cache, load generations) and Flutter (`BuildContext` helpers) |
| [`packages/clients/`](packages/clients/) | App shells inject SDK implementations of repository interfaces for [Repasar sessions and web purchases](packages/clients/repasar_client/), [anonymous PostHog analytics](packages/clients/posthog_analytics_client/), [Firebase authentication](packages/clients/firebase_authentication_client/) and [App Store and Play Store purchases](packages/clients/in_app_purchase_client/). |
| [`config/`](config/) | Build-time settings passed with `--dart-define-from-file`, such as the PostHog project token |
| [`packages/quiz_entitlements/`](packages/quiz_entitlements/) | Pure Dart rules for paid features: what each app limits (`FeaturePolicy`, set in `QuizAppConfiguration.featurePolicy`), and whether a user who owns and used what they did may use a feature |
| [`packages/quiz_database/`](packages/quiz_database/) | The Drift database of the user's data: tables, migrations and schema dumps (a data client, ADR 0011) |
| [`packages/quiz_search/`](packages/quiz_search/) | Question search: its contract and a disposable index rebuilt from the bundled questions |
| [`packages/repositories/`](packages/repositories/) | The repository layer, one package per domain ([ADR 0011](docs/decisions/0011-layers-and-repositories.md)): `question_bank_repository` (questions and glossary, loaded once), `settings_repository` (device preferences), `exam_preset_repository` (simulacro presets), `study_progress_repository` (answers and progress), `exam_repository` (simulacros in progress and finished), `entitlement_repository` (what the user may use under the app's policy, what they bought and prices, over the device's store and a local copy, [ADR 0012](docs/decisions/0012-entitlement-repository.md)), `search_repository` (question and glossary search), `analytics_repository` (what the apps count, before any provider), [`authentication_repository`](packages/repositories/authentication_repository/) (account identity and passwordless sign-in), [`account_session_repository`](packages/repositories/account_session_repository/) (account sessions, meaning sign-ins per device, and device history) |
| [`docs/decisions/`](docs/decisions/) | ADRs (behavioral and persistence decisions) and the decision log |
| [`docs/performance/`](docs/performance/) | Reproducible measurements supporting scaling changes |
| [`docs/workflow.md`](docs/workflow.md) | Parallel work: issues, worktrees, conflicts, commit conventions |
| [`plans/`](plans/) | Design proposals with a status lifecycle, plus the backlog index |
| [`profiles/`](profiles/) | nido profile with the development dependencies (macOS) |
| [`packages/quiz_app_test/`](packages/quiz_app_test/), [`packages/flutter_test_kit/`](packages/flutter_test_kit/) | Shared test helpers: fakes, fixtures, journeys, screenshots |
| [`tool/agent/`](tool/agent/) | Agent tools: screenshots, web capture, package scaffolding |
| [`tool/`](tool/) | `bootstrap.sh` (set up a checkout), `verify.sh` (quality gate), `regen.sh` (all generators) |
| [`CLAUDE.md`](CLAUDE.md) / `AGENTS.md` | Instructions for coding agents (root and per package) |
| [`.claude/`](.claude/) | Shared Claude Code hooks (and skills) |

The features are organized under `packages/quiz_app/lib/src`. Each feature keeps its
page/view widgets beside its BLoC or Cubit. Cross-feature composition lives in
`src/app`, navigation construction in `src/navigation`, and question-loading
adapters in `src/questions`. See the [`quiz_app` guide](packages/quiz_app/README.md) for the
detailed feature map.

## Question-bank edition

`pm_260326` is the current bank-edition identifier. The canonical editable
inputs are under
[`packages/questions_bank/transporte_mercancias_questions_bank/assets/pm_260326/`](packages/questions_bank/transporte_mercancias_questions_bank/assets/pm_260326/).
The JSON files in `assets/pm_260326_json/` are generated, checked-in runtime
assets.

[`packages/questions_bank/transporte_mercancias_questions_bank/upstream/pm_260326/`](packages/questions_bank/transporte_mercancias_questions_bank/upstream/pm_260326/)
is an archival copy of the upstream source files. It is not read by the compiler or the app. Make source
corrections in the package asset directory and regenerate JSON; update the
archive separately only when deliberately replacing the archived upstream
edition.

Answers that depend on their original positions are listed in
`assets/pm_260326/non_shuffleable.txt`. See the
[question-bank guide](packages/questions_bank/transporte_mercancias_questions_bank/README.md) before changing
source or overrides.

## Generate checked-in files

Run each command from the directory shown. Generated output is committed and
must not be edited by hand.

| Output | Working directory | Command |
| --- | --- | --- |
| Flutter localization classes | `packages/quiz_app` | `fvm flutter gen-l10n` |
| Drift database code | `packages/quiz_database` | `fvm dart run build_runner build` |
| Drift schema dumps, migration steps and schema test helpers | `packages/quiz_database` | `fvm dart run drift_dev make-migrations`, then `schema generate` (see its [README](packages/quiz_database/README.md#schema-dumps-and-migrations)) |
| Compiled question JSON | each bank in `packages/questions_bank/` | `fvm dart run tools/compile_question_assets.dart` |
| Question analysis report (`analysis/<edition>/report.md`) | each bank in `packages/questions_bank/` | `fvm dart run tools/analyze_questions.dart`, after compiling |

`fvm exec ./tool/regen.sh` runs all of these generators (or pass package names
to run a subset). The repository verification script runs them too and fails if
they leave tracked output different from the committed files. On a merge
conflict in generated output, resolve the source conflict first, then
regenerate (see [docs/workflow.md](docs/workflow.md)).

## Verify changes

Run the same quality gate used by CI from the repository root:

```sh
fvm exec ./tool/verify.sh
```

If Flutter 3.47.4 is already on `PATH`, run `./tool/verify.sh` directly. The
gate resolves each package from its lockfile, checks formatting, regenerates
checked-in files, runs static analysis, and runs tests in randomized order for
the app and all packages. The pure Dart packages are resolved, analyzed,
and tested with Dart rather than Flutter.

To check only part of the repository while iterating:

```sh
fvm exec ./tool/verify.sh --changed        # changed packages plus their dependents
fvm exec ./tool/verify.sh --only pm_app    # chosen packages (repeatable)
```

For a focused test while developing:

```sh
cd packages/quiz_app
fvm flutter test test/src/practice/bloc/practice_bloc_test.dart
```

To browse the component catalog:

```sh
cd widgetbook
fvm flutter run -d chrome -t src/main.dart
```

Keep changes scoped, include tests for behavioral changes, and include any
generator output in the same reviewable change.

## Behavioral decisions

The decisions most likely to be mistaken for incidental implementation details
are recorded explicitly:

- [Review retries](docs/decisions/0001-review-retry-semantics.md)
- [“Ever correct” lifetime progress](docs/decisions/0002-ever-correct-progress.md)
- [Session completion](docs/decisions/0003-session-completion.md)
- [Persistence versioning](docs/decisions/0004-persistence-versioning.md)
- [Question-domain package boundaries](docs/decisions/0005-question-domain-boundaries.md)
