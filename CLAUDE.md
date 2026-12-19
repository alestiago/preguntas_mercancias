# Agent guide: Preguntas Mercancías

Offline Flutter apps (Android + web) for studying official question banks.
One pub workspace (root `pubspec.yaml`, one `pubspec.lock`). `apps/` holds thin shells (configuration, brand, platform runners),
`packages/quiz_app` the features they share, and `widgetbook/` the catalog. The [README](README.md) is the full human guide; this file is the
short list of things an agent must not get wrong. Each package has its own
`CLAUDE.md` with package-specific rules.

## Commands

All Flutter/Dart commands go through FVM (Flutter pinned in `.fvmrc`).

| Task | Command (from repo root) |
| --- | --- |
| Check machine dependencies (macOS) | `nido doctor profiles/preguntas-mercancias.yaml` |
| Set up a fresh checkout or worktree | `./tool/bootstrap.sh` (leaves tracked files untouched) |
| Fast check of what you changed | `fvm exec ./tool/verify.sh --changed` |
| Check specific packages | `fvm exec ./tool/verify.sh --only quiz_app --only quiz_database` |
| Full quality gate (same as CI) | `fvm exec ./tool/verify.sh` |
| Regenerate all checked-in generated code | `fvm exec ./tool/regen.sh` |
| Regenerate the apps' Firebase settings (needs `firebase login`) | `fvm exec ./tool/configure_firebase.sh` |
| Compare app screenshots before and after a change | `fvm exec ./tool/agent/screenshots.sh capture before`, then `compare before` |
| See the real app in Chrome | `fvm exec ./tool/agent/web_screenshot.sh pm_app` |
| Create a package | `fvm exec ./tool/agent/new_package.sh <name> [--flutter] [--in <group>]` |
| One test file | `cd packages/quiz_app && fvm flutter test test/src/practice/bloc/practice_bloc_test.dart` |

Run at least `--changed` before saying a task is done. CI runs the full gate.
It needs nothing staged and prints one line per step; the full log is in
`build/verify.log`. To see a UI change, use the `run-app` skill.

## Agent tools

`tool/agent/` holds tools for this kind of work (screenshots, scaffolding). **You
may improve them or add new ones** whenever that makes your task easier or
faster, with care: prove they work, keep them non-destructive, and document
them. Read [tool/agent/README.md](tool/agent/README.md) first.

## Backend

- Run `pnpm install --frozen-lockfile` from the root with Node 24 and pnpm 11. Use [the backend tools](tool/agent/README.md#local-backend) to start the local stack, seed data and verify changes.
- `packages/ts/firebase-client` owns Firebase Admin, schemas and readers/writers. `packages/ts/user-repositories` owns transactions and business rules, including those that call Stripe, email or Firebase Auth through the interfaces in its `src/clients.ts`. Each SDK's implementation is its own `packages/ts/clients/<name>-client`. The API and admin portal read and write Firestore only through those repositories, never `stores` directly, and neither API endpoints nor the admin portal call a client. See [ADR 0013](docs/decisions/0013-backend-layers.md) and [ADR 0015](docs/decisions/0015-providers-behind-repositories.md). Keep the admin portal read-only. The Connect API owns authentication, authorization and input validation.
- An *account session* is one sign-in on one device (`AccountSessionRepository`, `AccountSessionsRepository`). A *practice session* is studying in the app. Never call either one just "session" in a new name.
- Use `./tool/agent/new_rpc.sh accounts UpdateProfile` as the pattern for a new v1 method. Edit the Protobuf and handler, update tests and regenerate both clients. Run `./tool/agent/verify_backend.sh` for the backend alone. The full and changed gates select it automatically when applicable.
- Use only local demo Auth and Firestore for seeds and integration tests. Never use development or production project credentials for these tasks.

## Never edit by hand

A hook in `.claude/settings.json` blocks these; regenerate instead.

| Path | Source of truth | Regenerate with |
| --- | --- | --- |
| `services/api/gen/`, `services/api/client/dart/lib/gen/` | `services/api/proto/` | `./tool/agent/generate_api.sh` |
| `packages/questions_bank/*/assets/*_json/` | The `.txt` files of the same edition | `tool/regen.sh` |
| `packages/quiz_database/lib/src/*.g.dart` | `quiz_database.dart` | `tool/regen.sh` |
| `packages/quiz_search/lib/src/database/*.g.dart` | `search_tables.drift` and `search_database.dart` | `tool/regen.sh` |
| `packages/quiz_database/drift_schemas/`, `*.steps.dart`, `test/drift/*/generated/` | `quiz_database.dart` and its `schemaVersion` | `tool/regen.sh` |
| `packages/quiz_app/lib/l10n/app_localizations*.dart` | `packages/quiz_app/lib/l10n/app_es.arb` | `tool/regen.sh` |
| `apps/*/lib/l10n/app_localizations*.dart` | The app's `lib/l10n/app_es.arb` | `tool/regen.sh` |
| `apps/*/lib/gen/assets.gen.dart` (flutter_gen) | The app's `assets/` and the `flutter:` and `flutter_gen:` sections of its `pubspec.yaml` | `tool/regen.sh` |
| `packages/questions_bank/*/analysis/*/report.md` | The compiled bank, `quiz_question_analysis` and the bank's `analysis/<edition>/polarity.txt` | `tool/regen.sh` |
| `apps/*/lib/firebase_options_*.dart` | The Firebase projects `repaso-stg` and `repaso-prod-9dcc3` | `tool/configure_firebase.sh` |
| `packages/questions_bank/*/upstream/` | Archival upstream copy. Not read by anything. Fix questions in the package assets instead. | — |

Commit generated output in the same change as its source.

## Rules that look incidental but are decisions

Read the ADR before changing the related code. A behavior change must update
the ADR (or add a new one) and its tests in the same change.

- Review retries stay open until answered correctly. See [ADR 0001](docs/decisions/0001-review-retry-semantics.md).
- Mastery is "ever correct" and sticky. See [ADR 0002](docs/decisions/0002-ever-correct-progress.md).
- Completion comes from `PracticeSessionConfiguration`. Never add boolean mode flags. See [ADR 0003](docs/decisions/0003-session-completion.md).
- Every schema change needs a forward migration and a migration test. See [ADR 0004](docs/decisions/0004-persistence-versioning.md).
- `quiz_*` packages are shared and never depend on `pm_*` or `scs_*` ones, or on a question bank (`packages/questions_bank/`), which belong to one product. See [ADR 0005](docs/decisions/0005-question-domain-boundaries.md).
- Features never ask which app they are in. What differs goes in `QuizAppConfiguration`, and exam rules in `ExamSpecification`. See [ADR 0007](docs/decisions/0007-one-app-many-products.md).
- The official exam is fixed; users configure simulacros through presets, and a result keeps a copy of its settings. See [ADR 0008](docs/decisions/0008-user-configured-simulacros.md).
- A simulacro in progress is saved with each answer and continues exactly where it was; a bank has one at most. See [ADR 0009](docs/decisions/0009-paused-simulacros.md).
- Place external SDK implementations in `packages/clients/` and their interfaces in the corresponding repository. Use `--in clients` or `--in repositories` when scaffolding them.
- Features reach data through one repository per domain (`packages/repositories/`), composed by BLoCs. Pages hand repositories to BLoCs and never call them; only `quiz_app`'s `app/` opens data clients (`quiz_database`, `quiz_search`). See [ADR 0011](docs/decisions/0011-layers-and-repositories.md).
- Bank IDs, section and question codes, preset ids, and `storageName` are stored user data. Don't change them after a release.
- Reusable components go in `packages/ui_kit`: generic, composed from widgets (even text), with an `AppFooStyle` and a story. Read [its CLAUDE.md](packages/ui_kit/CLAUDE.md) first. See [ADR 0006](docs/decisions/0006-design-system.md).
- `packages/question_tooling/` (compiler, analysis) is dev-only: only bank packages use it, as dev dependencies. See [its CLAUDE.md](packages/question_tooling/CLAUDE.md).
- `quiz_questions` is pure Dart. No Flutter imports. See [ADR 0005](docs/decisions/0005-question-domain-boundaries.md).

Smaller choices (the reason for a pattern, a rejected alternative) go in
[docs/decisions/log.md](docs/decisions/log.md), one dated line each.

## Code conventions

- Feature-first layout under `packages/quiz_app/lib/src/<feature>/` with a page, view,
  widgets and `bloc/` side by side.
- User-facing strings shared by every app go in `packages/quiz_app/lib/l10n/app_es.arb`, and those of one app in its own `lib/l10n/app_es.arb`. The configuration passes the app's delegate (`localizationsDelegates`) and reads its strings as `Localized` values (`title: (context) => PmLocalizations.of(context).appTitle`). Spanish is the only locale.
- A variable or parameter holding a localizations class is named `l10n`: `final l10n = AppLocalizations.of(context);` (or `PmLocalizations`, `ScsLocalizations`), never `localizations` or `strings`.
- New widgets in `ui_kit`, and those exposed through a `component_library.dart`, get a Widgetbook use case. Stories mirror the source path, like Dart tests.
- No abbreviations in new names: `ExamSpecification`, not `ExamSpec`.
- Tests share helpers through `packages/quiz_app_test` (fakes, fixtures, `QuizAppRobot`) and `packages/flutter_test_kit` (fonts, viewports, screenshots, `waitUntil`, `firstWithin`). Add helpers there, not in one package's `test/`.
- Generic utilities that know nothing about quizzes go in `packages/dart_kit` (pure Dart: `AsyncState`, `cacheSuccessfulFuture`, `LoadGeneration`) or `packages/flutter_kit` (Flutter, not widgets). Widgets go in `ui_kit`. In the TypeScript backend they go in `packages/ts/kit` (`@repasar/ts-kit`: durations, `Clock`, hashing).
- Formatted text is markdown (`**bold**` in an ARB), rendered with `MarkdownBody` from `flutter_kit`, which re-exports `flutter_markdown_plus`. Never depend on `flutter_markdown_plus` directly.
- Behavior changes need tests. Run tests in random order (the gate already does).

## Working in parallel

Several agents may work in this repo at the same time. Read
[docs/workflow.md](docs/workflow.md) before you start. In short:

- For now there is a single developer, so work is committed directly to `main`:
  no task branch or PR. This overrides the branch and PR steps here and in
  docs/workflow.md. Agents working at the same time still use worktrees.
- One task per git worktree and branch. Run `./tool/bootstrap.sh` in a new worktree.
- Work is tracked in GitHub Issues (`gh issue list`). Claim an issue before you
  start and reference it in commits: `feat(practice): … (#12)`.
- Shared hotspots (`packages/quiz_app/lib/src/app/`, `packages/quiz_app/lib/src/navigation/`,
  Drift schema, `app_es.arb`, `tool/`) conflict easily. Keep those edits small and rebase often.
- On a conflict in a generated file, take either side, then run `tool/regen.sh`.

## Where knowledge lives

| Kind | Location |
| --- | --- |
| Product and architecture decisions | `docs/decisions/` (ADRs and the decision log) |
| Design proposals for upcoming work | `plans/` (see `plans/README.md` for the lifecycle) |
| Who is doing what | GitHub Issues |
| How to do recurring tasks | `.claude/skills/` |
| Measurements | `docs/performance/` |
| One person's preferences | Personal Claude memory, not the repo |

If you learn something that the next agent would get wrong, add it to the right
file above in the same change.
