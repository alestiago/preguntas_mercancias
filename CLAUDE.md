# Agent guide: Preguntas Mercancías

Offline Flutter app (Android + web) for studying the Spanish mercancías
question bank. Monorepo: `apps/`, `widgetbook/`, and the packages under
`packages/`. The [README](README.md) is the full human guide; this file is the
short list of things an agent must not get wrong. Each package has its own
`CLAUDE.md` with package-specific rules.

## Commands

All Flutter/Dart commands go through FVM (Flutter pinned in `.fvmrc`).

| Task | Command (from repo root) |
| --- | --- |
| Check machine dependencies (macOS) | `nido doctor profiles/preguntas-mercancias.yaml` |
| Set up a fresh checkout or worktree | `./tool/bootstrap.sh` |
| Fast check of what you changed | `fvm exec ./tool/verify.sh --changed` |
| Check specific packages | `fvm exec ./tool/verify.sh --only pm_app --only packages/quiz_persistence` |
| Full quality gate (same as CI) | `fvm exec ./tool/verify.sh` |
| Regenerate all checked-in generated code | `fvm exec ./tool/regen.sh` |
| One test file | `cd apps/pm_app && fvm flutter test test/src/practice/bloc/practice_bloc_test.dart` |

Run at least `--changed` before saying a task is done. CI runs the full gate.

## Never edit by hand

A hook in `.claude/settings.json` blocks these; regenerate instead.

| Path | Source of truth | Regenerate with |
| --- | --- | --- |
| `packages/pm_questions_bank/assets/pm_260326_json/` | `packages/pm_questions_bank/assets/pm_260326/*.txt` | `tool/regen.sh` |
| `packages/quiz_persistence/lib/src/database/*.g.dart` | `quiz_database.dart` | `tool/regen.sh` |
| `apps/pm_app/lib/l10n/app_localizations*.dart` | `apps/pm_app/lib/l10n/app_es.arb` | `tool/regen.sh` |
| `pm_260326/` (repo root) | Archival upstream copy. Not read by anything. Fix questions in the package assets instead. | — |

Commit generated output in the same change as its source.

## Rules that look incidental but are decisions

Read the ADR before changing the related code. A behavior change must update
the ADR (or add a new one) and its tests in the same change.

- Review retries stay open until answered correctly. See [ADR 0001](docs/decisions/0001-review-retry-semantics.md).
- Mastery is "ever correct" and sticky. See [ADR 0002](docs/decisions/0002-ever-correct-progress.md).
- Completion comes from `PracticeSessionConfig`. Never add boolean mode flags. See [ADR 0003](docs/decisions/0003-session-completion.md).
- Every schema change needs a forward migration and a migration test. See [ADR 0004](docs/decisions/0004-persistence-versioning.md).
- `quiz_*` packages are shared and never depend on `pm_*` or `scs_*` ones, which belong to one product. See [ADR 0005](docs/decisions/0005-question-domain-boundaries.md).
- The database file is named `pm_persistence` on purpose. Renaming it loses users' progress.
- Reusable components go in `packages/ui_kit`: generic, composed from widgets (even text), with an `AppFooStyle` and a story. Read [its CLAUDE.md](packages/ui_kit/CLAUDE.md) first. See [ADR 0006](docs/decisions/0006-design-system.md).
- `quiz_questions` is pure Dart. No Flutter imports. See [ADR 0005](docs/decisions/0005-question-domain-boundaries.md).

Smaller choices (the reason for a pattern, a rejected alternative) go in
[docs/decisions/log.md](docs/decisions/log.md), one dated line each.

## Code conventions

- Feature-first layout under `apps/pm_app/lib/src/<feature>/` with a page, view,
  widgets and `bloc/` side by side.
- User-facing strings go in `app_es.arb`. Spanish is the only locale.
- New widgets in `ui_kit`, and those `pm_app` exposes through `component_library.dart`, get a Widgetbook use case. Stories mirror the source path, like Dart tests.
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
- Shared hotspots (`apps/pm_app/lib/src/app/`, `apps/pm_app/lib/src/navigation/`,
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
