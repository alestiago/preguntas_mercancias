---
status: draft
updated: 2026-12-01
issue: none yet; file W items once this is active
---

# Plan: reuse the app for other question banks

Prepare the repository so that a second app, `scs_preguntas` (nursing
questions), is a new bank plus a thin app shell. `pm_app` must behave the same
throughout. Building `scs_preguntas` itself is out of scope.

## Where we are

The domain, persistence and practice logic are already mostly bank-agnostic.
What ties them to mercancías:

| Coupling | Where |
| --- | --- |
| Exactly four options (A–D) and a mandatory `norma` | `Question`, `QuestionJsonCodec` |
| Text fields and `1A`-style section codes | `QuestionTxtParser` |
| One global manifest; asset path and compiler bound to it | `pm_questions_bank` |
| Manifest used directly by the UI and the draw | `practice_section_selector.dart`, `draw_simulacro_questions.dart` |
| Default section `'1A'`, simulacro of 30 | `practice_session_config.dart`, `practice_launch.dart`, `draw_simulacro_questions.dart` |
| Sections are codes with no readable title | manifest, section selector, history header |
| App title, onboarding copy, "Norma" label | `app_es.arb` |
| Truck illustration | `onboarding/` |
| Database name `pm_persistence` | `quiz_database.dart` |
| Package and generated-file paths | `tool/`, `.claude/hooks/`, `.gitattributes` |

## Target

```text
apps/pm_app   apps/scs_preguntas        thin shells: config, branding, art, runners
        |
packages/quiz_app                       features, navigation, shared strings (from pm_app)
        |
packages/ui_kit                         theme and generic widgets (started; rest in U03–U07)
packages/quiz_persistence               progress and settings
packages/quiz_questions                 domain, ingestion, generic bank loader and manifest

packages/pm_questions_bank              mercancías content only
packages/scs_enfermero_questions_bank   nursing content only (source text is in)
```

`quiz_*` and `ui_kit` are shared. `pm_*` and `scs_*` belong to one product. A
shared package never depends on a product's; `verify.sh` enforces it. `widgetbook`
is exempt: it shows `pm_app` widgets until W06 moves them.

- **One repository.** A shared change and both apps are verified together.
  Rejected: separate repositories (versioning cost for one developer).
- **One app per bank.** Rejected: Android flavors of one app. Every brand's
  content and art would meet in one package, and web has no flavors to match.
- **Configuration is values, not flags.** A shell passes a `QuizAppConfig`:
  title, theme, sections, exam rules, onboarding steps and illustration,
  loading indicator, catalog loader, database name. No `isNursing` checks
  (same spirit as ADR 0003).
- **One database per app.** No bank column, so no schema migration. `pm_app`
  keeps the name `pm_persistence`, or existing progress is lost. If both web
  apps share an origin, their storage needs separate names too, including
  settings keys.

## Items, in order

| ID | Item | Done when | Size |
| --- | --- | --- | --- |
| W01 | Profile the nursing bank. **Done except the exam rules**; see below | The whole list is stored and checked in `packages/scs_enfermero_questions_bank` | S |
| W02 | Domain fits both banks: optional reference instead of a mandatory `norma`, and a bank without sections. Options stay A–D | Both banks load; mercancías JSON and stored answers still decode | S–M |
| W03 | Bank as a value: `QuestionBankManifest` with sections (`code`, `title`), loader and compiler in `quiz_questions`; the loader takes a `loadString` function, so it stays pure Dart. Each bank supplies its own source parser | `pm_questions_bank` holds only content, manifest and parser; compiled JSON is byte-identical | M |
| W04 | Exam rules as a value, and `QuizAppConfig` inside `pm_app`: removes `'1A'`, 30, the manifest imports, title, onboarding copy and art, and database name from feature code | Nothing under `home`, `practice`, `history`, `settings` imports a bank; a test runs the app on a fake bank | M |
| W05 | **Done** for the theme: `ui_kit` exists, with the seed color as a parameter (#8, #12). Other components continue in #9–#11, #13, #14 | A second theme renders in Widgetbook | M |
| W06 | Move features and shared strings to `packages/quiz_app`; `pm_app` becomes the shell | `pm_app` is config, art and runners; tests move with their code | L |
| W07 | **Done.** `pm_app` is in `apps/`, shared packages are `quiz_*`, and tooling reads pubspecs | Adding a package touches one list (`tool/packages.sh`) | S |
| W08 | Brand metadata, which closes R25: final `applicationId`, label, icons, web manifest | No `com.example` or `pm_app` label visible to a user | S |

W01 decided the size of W02. W02–W04 can land while
`ui_kit` continues. W06 moves most of `pm_app`, so do it with no other branch open.

### What W01 found

[`scs_enfermero_questions_bank`](../packages/scs_enfermero_questions_bank/README.md): the
SCS "Enfermera/o" list, 540 questions in Spanish. Four options and one answer
each, so **the A–D model and the stored answers need no change**. No images.

Two things do not fit today:

- **No `norma`.** It is mandatory in `Question` and the JSON codec, and the
  feedback screen always shows it.
- **No sections.** `Question.section` is mandatory, and `QuestionTxtParser`
  would turn every code into its own section. The section selector and the
  simulacro draw group by section too. Start with one section and hide the
  selector when there is only one; grouping by syllabus topic is editorial work.

Sources must be cited in the app (`QuizAppConfig` gets a credits text).

## Adjust work already under way

- **#6 (truck loader)** would put the truck in home, history and practice.
  Make the loading indicator injectable, and keep the truck in `pm_app`.
- **#10 and #13** should follow [ADR 0006](../docs/decisions/0006-design-system.md):
  widget slots and a style class instead of string parameters.
- **#6 and #8** link to `TRUCK_LOADER_PLAN.md` and `UI_KIT_PLAN.md`, which are
  not in the repository. Push them, or fix the links.

The web runners each carry `sqlite3.wasm` and `drift_worker.js`. When the second
app exists, add a check that the copies match, so a Drift upgrade cannot miss one.

## Not now

Remote or updatable banks, several banks in one app, a pub workspace, other languages
unless W01 requires one.

## ADRs

- New: bank-as-value and app configuration (W03, W04).
- New or extended ADR 0006: `quiz_app` boundary (W06).
- Update ADR 0005: loader and manifest move to `quiz_questions` (W03).
- ADR 0004 applies if W02 changes what stored answers mean.

## Open questions

1. Does the nursing exam differ: length, time limit, penalty for wrong answers?
   Today's simulacro has none of the last two. Penalties would be new behavior,
   not config.
2. Is this 2023 list the one to prepare for, or will a later call replace it?
3. Is any `pm_app` build in users' hands? If not, W08 can still change its id freely.
