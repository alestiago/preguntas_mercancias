---
status: active
updated: 2026-12-02
issue: none yet; file W items once this is active
---

# Plan: reuse the app for other question banks

Prepare the repository so that a second app, `scs_preguntas` (nursing
questions), is a new bank plus a thin app shell. `pm_app` must behave the same
throughout. Building `scs_preguntas` itself is out of scope.

## Target

```text
apps/pm_app   apps/scs_preguntas        thin shells: config, branding, art, runners
        |
packages/quiz_app                       features, navigation, shared strings (from pm_app)
        |
packages/ui_kit                         theme and generic widgets (started; rest in U03–U07)
packages/quiz_persistence               progress and settings
packages/quiz_questions                 domain, ingestion, generic bank loader and manifest

packages/questions_bank/
  transporte_mercancias_questions_bank  mercancías content only
  scs_enfermero_questions_bank          nursing content only (source text is in)
```

`quiz_*` and `ui_kit` are shared. `pm_*`, `scs_*` and the question banks belong to one product. A
shared package never depends on a product's; `verify.sh` enforces it. `widgetbook`
is exempt: it shows `pm_app` widgets until W06 moves them.

- **One repository.** A shared change and both apps are verified together.
  Rejected: separate repositories (versioning cost for one developer).
- **One app per bank.** Rejected: Android flavors of one app. Every brand's
  content and art would meet in one package, and web has no flavors to match.
- **Configuration is values, not flags**: `QuizAppConfiguration` and
  `ExamSpecification`. The rules are in
  [ADR 0007](../docs/decisions/0007-one-app-many-products.md).

## Items, in order

| ID | Item | Done when | Size |
| --- | --- | --- | --- |
| W01 | Profile the nursing bank. **Done except the exam rules**; see below | The whole list is stored and checked in `packages/questions_bank/scs_enfermero_questions_bank` | S |
| W02 | **Done.** Optional `reference`; a bank may have one section | Both banks load | S |
| W03 | **Done.** `QuestionBankManifest`; loader, parser and compiler shared | Bank packages hold only content and a manifest | M |
| W04 | **Done.** `QuizAppConfiguration`, `ExamSpecification`, bank-scoped storage | A test runs the app on a bank unlike mercancías | M |
| W05 | **Done.** `UiKitTheme`; no Material in the public API of `ui_kit`. Other components continue in #9–#11, #13, #14 | Another brand renders in Widgetbook | M |
| W06 | **Done.** Features are in `packages/quiz_app` | `pm_app` is configuration, art and runners | L |
| W07 | **Done.** Apps in `apps/`, tooling reads pubspecs | Adding a package touches one list (`tool/packages.sh`) | S |
| W08 | **Done** for IDs, names and web metadata of `pm_app`. Release signing is still the debug key | No `com.example` or `pm_app` label visible to a user | S |
| W10 | **Done.** Create `apps/scs_preguntas`. Icons are Flutter's defaults; exam rules are still a placeholder | It runs on Android and web, with no change to a shared package | S |

### What W01 found

[`scs_enfermero_questions_bank`](../packages/questions_bank/scs_enfermero_questions_bank/README.md): the
SCS "Enfermera/o" list, 540 questions in Spanish. Four options and one answer
each, so **the A–D model and the stored answers need no change**. No images.

It has no references and no sections (one section, `ENF`). Grouping by syllabus
topic is editorial work, easier before the first release.

Sources must be cited in the app (`questionCredits`).

## Adjust work already under way

- **#6 (truck loader)** must stay in `pm_app`. `AppLoadingIndicator` needs a way
  for a brand to replace it, such as a builder in `UiKitThemeData`.
- **#10 and #13** should follow [ADR 0006](../docs/decisions/0006-design-system.md):
  widget slots and a style class instead of string parameters.
- **#6 and #8** link to `TRUCK_LOADER_PLAN.md` and `UI_KIT_PLAN.md`, which are
  not in the repository. Push them, or fix the links.

The web runners each carry `sqlite3.wasm` and `drift_worker.js`. **Done:** the
gate checks that the copies match.

## Not now

Remote or updatable banks, several banks in one app, a pub workspace, other languages
unless W01 requires one.

## Open questions

1. Does the nursing exam differ: length, time limit, penalty for wrong answers?
   Today's simulacro has none of the last two. Penalties would be new behavior,
   not config.
2. Is this 2023 list the one to prepare for, or will a later call replace it?
