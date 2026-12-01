# Decision log

Small decisions that don't warrant an ADR but would otherwise be lost: why a
pattern exists, an alternative that was rejected, a convention that was agreed.
Add new entries at the top, one or two lines each. Promote an entry to an ADR
when it starts to govern product behavior or stored data.

Format: `- YYYY-MM-DD: decision. Why. (refs: #issue, ADR, plan, commit)`

## Entries

- 2026-12-01: Apps live in `apps/`. Shared packages are named `quiz_*` (were `pm_questions`, `pm_persistence`); `pm_*` and `scs_*` belong to one product, and `tool/verify.sh` rejects a shared package that depends on a product's. The database file keeps its old name `pm_persistence`, or users lose progress. Rejected: a separate models package (`quiz_questions` already is one, with a separate ingestion entry point). Older entries and plans use the old names. (refs: plans/WHITE_LABEL_PLAN.md, ADR 0005)
- 2026-12-01: The nido profile installs the `.fvmrc` version by name from `$HOME` and runs `pub get` itself instead of calling `tool/bootstrap.sh`. Why: a bare `fvm install` in the repo rewrites tracked files. Once #4 is fixed, the profile can call `bootstrap.sh`. (refs: #4, profiles/preguntas-mercancias.yaml)
- 2026-11-06: The onboarding illustration is one shared scene over the `PageView`, not art inside each page: a fixed truck while the road scrolls, wheels turned by distance / radius from `PageController.page`. No mascot. Why: it follows the swipe exactly (half a swipe moves it half way, back reverses it), needs no extra animation controller, and a sober technical look suits adults paying for exam prep. Rejected: per-page illustrations (more art to keep consistent) and a cartoon mascot (reads as childish for this audience). (refs: #5, plans/ONBOARDING_PLAN.md)
- 2026-11-06: Widgetbook wraps `pm_app` widgets that load assets in `PmAppAssets`, which maps `assets/...` to `packages/pm_app/assets/...`. Why: `pm_app` is the root app in production but a dependency in Widgetbook, so the same asset key resolves differently. Rejected: a `package:` parameter on every `pm_app` asset widget. (refs: #5)
- 2026-11-06: Onboarding never blocks the app. A failed flag read sends the user home, and a failed write still moves on (onboarding may show again next launch). `SettingsBloc` emits completion before persisting. Why: a preferences error must not lock someone out of an offline study app. (refs: #2, plans/ONBOARDING_PLAN.md)
- 2026-11-06: `OnboardingPage` takes an `onFinished` callback instead of an exit-mode enum. The gate persists completion; a replay just pops. Why: the caller already knows what finishing means, and an enum would be a mode flag in disguise (see ADR 0003's spirit). (refs: #2)
- 2026-11-06: The onboarding-completed flag lives in shared_preferences behind `SettingsStore`, not in Drift. Why: it is a device preference, not study data, so it needs no schema migration and survives a progress reset. (refs: #1, plans/ONBOARDING_PLAN.md)
- 2026-11-06: Work tracking moves to GitHub Issues. Plans in `plans/` hold designs only and carry a status header. Why: parallel agents need a claimable, lockable list of who is doing what. Commit messages alone ("R23, R18") don't show which work is open. (refs: docs/workflow.md)
- 2026-11-06: Agent instructions live in `CLAUDE.md` (root and one per package). `AGENTS.md` is a symlink to the root file. Why: one source of truth for every coding agent, and package rules load only when an agent works in that package.
- 2026-11-06: Generated files stay committed. Parallel branches resolve conflicts by regenerating (`tool/regen.sh`), not by merging by hand. Why: the app and web build need the assets without running generators, and CI already checks that generated output matches its sources.
- 2026-09-19: Prefer composition and small value objects over inheritance. Add an abstract interface only where implementations actually vary. (refs: plans/ABSTRACTION_REFACTORING_PLAN.md)
- 2026-09-19: A drafted explanation corpus needs human review. An LLM may draft prose but must not choose the authoritative legal source or its historical version. (refs: plans/QUESTION_EXPLANATIONS_PLAN.md)
