# Decision log

Small decisions that don't warrant an ADR but would otherwise be lost: why a
pattern exists, an alternative that was rejected, a convention that was agreed.
Add new entries at the top, one or two lines each. Promote an entry to an ADR
when it starts to govern product behavior or stored data.

Format: `- YYYY-MM-DD: decision. Why. (refs: #issue, ADR, plan, commit)`

## Entries

- 2026-12-02: The practice footer has no `Spacer`, so each button can take half the width. Why: the `Spacer` took a third, and "Siguiente" wrapped mid-word on phones. A test compares the height of both labels. (refs: plans/WHITE_LABEL_PLAN.md)
- 2026-12-02: The score pill has a check icon, so "1/1 (100%)" reads as correct answers, not as progress through the session. `AppPill` styles an icon through `iconSize` and `iconColor`. Why: users read the score as "question 1 of 1" while the header said "Pregunta 1 de 30".
- 2026-12-02: The exam summary shows the right answer of every question missed or skipped. Why: with `EndOfExamFeedback`, it is the only place where the person learns it. (refs: ADR 0007)
- 2026-12-02: `scs_preguntas` copies the Android and web runners of `pm_app` (renamed IDs) instead of a fresh `flutter create`. Why: `flutter create` outside the repo used another Flutter and Gradle wrapper than the one pinned in `.fvmrc`. The app uses its own blue and says it is unofficial in `questionCredits`, so it doesn't pass for the Servicio Canario de la Salud. (refs: plans/WHITE_LABEL_PLAN.md W10)
- 2026-12-02: The gate checks that every `apps/*/web` ships the same `sqlite3.wasm` and `drift_worker.js` (`pm_check_web_runtime`). Why: a Drift upgrade must update every app. (refs: plans/WHITE_LABEL_PLAN.md)
- 2026-12-02: Agent tools live in `tool/agent/`, and agents may improve or add to them with care (tool/agent/README.md). Shared gate scripts stay in `tool/`, because CI, nido and people call them.
- 2026-12-02: Test helpers are packages: `quiz_app_test` (fakes, fixtures, `QuizAppRobot`, screenshot journeys) and `flutter_test_kit` (fonts, viewports, screenshots; generic). Rejected: a `dart_test_kit` for now, since no pure Dart helper is generic yet. Screenshot tests live in `apps/<app>/test_screenshots/`, outside `test/`, so the gate never runs them: they need real fonts and compare only on the machine that captured.

- 2026-12-02: The repository is one pub workspace: the root `pubspec.yaml` lists every package, and one `pubspec.lock` pins them all. Why: per-package lockfiles had drifted (tests ran on versions the app didn't ship). The workspace list is also the package order that `tool/` uses.

- 2026-12-01: New lockfiles start from an existing package's lockfile, not from `pub get` alone. Why: a fresh resolve picks newer versions, so a package's tests would run on versions that the app doesn't ship. (refs: ADR 0007)

- 2026-12-01: No abbreviations in new names (`ExamSpecification`, not `ExamSpec`; `configuration`, not `config`). Why: clearer for new readers and agents. Existing names change when their code is reworked. (refs: plans/WHITE_LABEL_PLAN.md)
- 2026-12-01: Apps live in `apps/`. Shared packages are named `quiz_*` (were `pm_questions`, `pm_persistence`); `pm_*` and `scs_*` belong to one product, and `tool/verify.sh` rejects a shared package that depends on a product's. The database file kept its old name until ADR 0007. Rejected: a separate models package (`quiz_questions` already is one, with a separate ingestion entry point). Older entries and plans use the old names. (refs: plans/WHITE_LABEL_PLAN.md, ADR 0005)
- 2026-12-01: `tool/bootstrap.sh` (and the nido profile, which calls it) installs the `.fvmrc` version by name from `$HOME`. Why: a bare `fvm install` in the repo rewrites `.fvmrc` and `.gitignore` and adds `.vscode/settings.json`. `fvm flutter` still finds the version through `.fvmrc`. (refs: #4)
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
