---
status: done
updated: 2026-12-10
issue: none yet; one issue per L item once approved
---

# Repository layers plan

Refactor the apps to the four layers of the
[Very Good Ventures architecture](https://engineering.verygood.ventures/architecture/architecture/):
data clients at the bottom, **one repository per domain** above them, BLoCs
and Cubits that compose repositories, and pages that only talk to their BLoCs.
Besides the counts under «Qué preguntas salen» (L04), no user-visible change:
every phase ships with the gate green and the screenshots unchanged
(`tool/agent/screenshots.sh compare`).

## Why

Today nothing is a repository in that sense (the only `*Repository` types,
in `quiz_entitlements`, have no implementation). BLoCs receive *stores* and
*searches* directly, and some rules live where they shouldn't:

| Today | What it is | Problem |
| --- | --- | --- |
| `QuestionProgressStore` (`quiz_persistence`) | A repository interface next to its Drift client | Two domains in one: answers and progress, and simulacros (attempts and results). 16 methods, 551 lines of Drift implementation. |
| `ExamPresetStore`, `SettingsStore` | Repositories named *Store* | Bundled with their Drift and shared-preferences clients |
| `QuestionSearch`, `GlossarySearch` (`quiz_search`) | Data clients (search indexes) | Indexing is started from the composition root |
| `LoadQuestionCatalog`, `LoadGlossary` typedefs + caching in `AppDependencies` | A data client plus repository rules in `app/` | Only `HomePage` gets the loader. Every other page needs the catalog passed by constructor, so the preset editor can't get it from Settings. |

Rules the layers would fix:

- Pages that read a store themselves: `ExamSetupPage._drawHistory`,
  `confirmReplacingExamAttempt` and `discardExamAttempt` in
  `exam_attempt_actions.dart`, and the `watch` closures built in
  `history_page.dart` and `answer_history_view.dart`.
- Business rules in the composition root: `AppDependencies.loadQuestionCatalog`
  loads the glossary with the catalog and starts search indexing.

## Target

### Layers and dependency rule

| Layer | Holds | May depend on |
| --- | --- | --- |
| Data | Clients for one source each: the Drift databases, shared preferences, the bundled assets. No domain rules. | Third-party packages, `quiz_questions` (pure models), `dart_kit` |
| Repository | One package per domain. Composes data clients, applies the domain's rules, exposes domain models. No Flutter, no other repository. | Data clients, `quiz_questions`, `dart_kit` |
| Business logic | BLoCs and Cubits of a feature. Composes one or more repositories. | Repositories |
| Presentation | Pages, views, widgets. Creates its BLoCs, injecting repositories from the context. Never calls a repository itself. | BLoCs |

### Repositories

| Repository | Domain | Composes | Replaces |
| --- | --- | --- | --- |
| `QuestionBankRepository` | The bank's content: questions (`QuestionCatalog`) and glossary, loaded once and cached, the glossary watchable | Bundled assets client (`QuestionBankLoader`) | `LoadQuestionCatalog`, `LoadGlossary`, the caching in `AppDependencies`, `WatchedValue<Glossary>` |
| `StudyProgressRepository` | Answers, lifetime progress, answer history, and which questions are answered or still failed (`QuestionDrawHistory`) | Quiz database client | The progress half of `QuestionProgressStore` |
| `ExamRepository` | Simulacros: the one in progress (ADR 0009) and saved results | Quiz database client | The simulacro half of `QuestionProgressStore` |
| `ExamPresetRepository` | Presets and the last one used (ADR 0008) | Quiz database client | `ExamPresetStore` |
| `SettingsRepository` | Device preferences: answer shuffle, onboarding | `shared_preferences` | `SettingsStore` |
| `SearchRepository` | Finding questions and glossary terms, and keeping their indexes current | Search database client | `QuestionSearch`, `GlossarySearch`, and the indexing in `AppDependencies` |

`Analytics` stays a cross-cutting service, not a repository.
`EntitlementRepository` and `FeatureUsageRepository` already follow the
pattern and get implementations when entitlements are connected.

### Data clients

| Client | From |
| --- | --- |
| `QuizDatabase` (Drift: tables, DAOs, migrations, schema dumps) | `quiz_persistence/lib/src/database/` |
| `SearchDatabase` (Drift FTS indexes) | `quiz_search` |
| Bundled assets (`QuestionBankLoader` with `rootBundle.loadString`) | `quiz_questions`, `app/load_question_catalog.dart` |
| `shared_preferences` | third party, used directly |

## Decisions to take first (L00)

Done: [ADR 0011](../../docs/decisions/0011-layers-and-repositories.md) records
them as proposed below.

1. **Names.** `*Repository` for the repository layer, and *Store* retired.
   Package names: `*_repository` (as VGV) under `packages/repositories/`,
   or the `quiz_` prefix every shared package has today. Both are shared for
   `tool/packages.sh`, which only looks for `pm_`/`scs_`. Proposal:
   `packages/repositories/<domain>_repository`.
2. **One package per repository**, so pubspecs enforce "no repository depends
   on another" (the `depend_on_referenced_packages` lint rejects the import).
   One `quiz_repositories` package can't enforce it. Proposal: one package
   each.
3. **Shared models.** `QuestionAnswerRecord` is used by both progress and
   simulacros, and `ExamResultSettings` by results and attempts. A repository
   can't import another's models. Proposal: models used by more than one
   repository go to the database client package or to `quiz_questions` when
   they are pure question domain. The rest moves with its repository.
4. **The answer-and-attempt transaction.** Today `recordAnswer(answer,
   examAttempt:)` saves an answer and the simulacro in progress atomically
   (ADR 0009). Proposal: the database client offers DAOs and `transaction`.
   `StudyProgressRepository.recordAnswer` writes progress, and
   `ExamRepository.recordAnswer` writes progress and the attempt in one
   transaction through the same DAOs. Neither repository depends on the
   other.
5. **Resetting progress.** «Reiniciar progreso» clears answers and
   simulacros. Proposal: `ProgressResetCubit` calls both repositories'
   `clear`. Each is idempotent, so a partial failure is retried by the
   user.
6. **Who starts search indexing.** A repository can't depend on
   `QuestionBankRepository`. Proposal: the BLoC that loads the catalog
   (`HomeBloc`) asks `SearchRepository` to index it, in the background, as
   `AppDependencies` does today.
7. **Fakes.** Fake repositories replace the fake stores in `quiz_app_test`.
   `QuizAppRobot` and the page tests don't change. In-memory Drift instead of
   fakes (open in ABSTRACTION_REFACTORING_PLAN) can be tried per repository
   later.

## Phases

Each phase is one or more issues, ships on its own and leaves the gate green.
Phases 1 and 2 don't depend on the database split and can start right after
L00.

### Phase 1: question bank (unblocks the counts under «Qué preguntas salen»)

| ID | Item |
| --- | --- |
| L01 | Done. Create `question_bank_repository`: `QuestionBankRepository` with `loadCatalog()` (cached, retried after a failure, like `cacheSuccessfulFuture` today), `loadGlossary()` and `watchGlossary()`. Move the caching out of `AppDependencies`. Tests for caching and retry. |
| L02 | Done. Provide it in `QuizApp`. `HomeBloc` receives it instead of `LoadQuestionCatalog`, and starts search indexing after the catalog loads (decision 6). Delete the typedefs and `HomePage.loadQuestionCatalog`. |
| L03 | Done with L02, since the glossary left `AppDependencies` with the caching. The glossary readers (question prompt links, glossary page) read it from the repository instead of `WatchedValue<Glossary>`. |
| L04 | Done. Move the draw history read out of `ExamSetupPage._start` into a Cubit. Then add `ExamDrawCountsCubit` (composes `QuestionBankRepository` and the progress store; the progress repository replaces it in phase 4), and the counts under each segment of the preset editor. |

### Phase 2: settings

| ID | Item |
| --- | --- |
| L05 | Done; A08 (a watched value) left for later, since the repository already keeps the preference in a `WatchedValue`. Create `settings_repository`: `SettingsRepository` over `shared_preferences`, moved from `quiz_persistence`'s `SharedPreferencesSettingsStore`, with its tests. `SettingsBloc` and the onboarding gate use it. Consider A08 (a watched value) here. |

### Phase 3: the quiz database client

| ID | Item |
| --- | --- |
| L06 | Done, without the DAOs: the stores still query the database themselves, and their queries move into DAOs as L07–L09 turn them into repositories, so they are written once. The migration tests now check rows instead of reading through the stores, so `quiz_database` doesn't depend on `quiz_persistence`. A boundary check keeps features off the database. Extract the Drift `QuizDatabase` from `quiz_persistence` into a data client package (`quiz_database`): tables, migrations, `drift_schemas/`, generated steps and migration tests, plus DAOs for the operations the stores do today. No schema change, so no new version (ADR 0004). `quiz_persistence`'s stores run on it unchanged. Update the generated-path table in `CLAUDE.md`, the protect hook and ADR 0004's paths in the same change. |

### Phase 4: presets, progress and simulacros

| ID | Item |
| --- | --- |
| L07 | Done. No DAOs: the preset tables are this repository's alone, so it queries them itself. `AppDependencies` now opens the database and closes it after the store and repository that share it (`openDriftStores` is gone). Create `exam_preset_repository` from `ExamPresetStore` and its Drift implementation, on the database client. The exam setup, presets and editor Cubits use it. |
| L08 | Done. «Reiniciar progreso» already clears both (L10's first half). The simulacro's answer joins the store's transaction through `recordExamAnswer(attempt, recordAnswer: …)` instead of DAOs (ADR 0011, decision 4). `FakeQuestionProgressStore` keeps `recordAnswer`/`recordedAnswers` as shortcuts to its study progress until L10 deletes it. Create `study_progress_repository`: snapshot (load and watch), answer history, `recordAnswer`, `clear`, and `QuestionDrawHistory` (answered codes, mistake codes). Its readers move: home, section selection, practice, answer history, `ExamDrawCountsCubit`. |
| L09 | Done. `QuestionProgressStore` became `ExamRepository` (and `FakeQuestionProgressStore` `FakeExamRepository`). Reading and discarding the simulacro in progress moved from page helpers into `PendingExamAttemptCubit`, which the app now provides for every screen. Create `exam_repository`: attempt (save, load, watch, discard), results (record, watch, load by ids, questions), `recordAnswer` with the attempt (decision 4), `clear`. Its readers move: practice, pending attempt card, exam history and result, exam setup. `confirmReplacingExamAttempt` and `discardExamAttempt` move from page helpers into a Cubit. |
| L10 | Done with L08 and L09: the reset clears both, and the store and its fake are gone. The fake's shortcuts to its study progress went too (2026-12-10): tests pass their own `FakeStudyProgressRepository`. `ProgressResetCubit` composes both `clear`s (decision 5). Delete `QuestionProgressStore` and its fake. |

### Phase 5: search

| ID | Item |
| --- | --- |
| L11 | Done. `SearchRepository` takes the two `quiz_search` indexes as data clients and indexes before every search; `findAllCodes` left the search view for `QuestionSearchBloc`. Create `search_repository` over the search database client: question and glossary search, `findAllCodes`, indexing. `quiz_search` keeps only the client (`SearchDatabase`, the indexes). The search, answer history and glossary BLoCs use it. |

### Phase 6: close

| ID | Item |
| --- | --- |
| L12 | Done: `layers_test.dart` in `quiz_app`, the glossary through `GlossaryTermsCubit`, the docs and ADRs. quiz_persistence was deleted in L09. Delete `quiz_persistence` once empty. `AppDependencies` holds repositories and clients only, with no rules. Add a conventions test that no file under `lib/src/**/view/` or `*_page.dart` calls a repository except to create a BLoC. Update the READMEs, the `CLAUDE.md` files, ADR 0005 (package boundaries) and the new ADR's consequences. Move this plan to `archive/`. |

## Risks

- **Hotspots.** `app/`, the Drift schema, `quiz_app_test` and the robot are
  shared and conflict easily (docs/workflow.md). Keep each item small, and
  don't run two phase-4 items at the same time.
- **The atomic answer write** (decision 4) is the one place where splitting
  could change behavior. L09 needs a test that an answer and its attempt are
  saved together or not at all.
- **More packages** mean a longer gate. Measure `verify.sh` before L01 and
  after L12, and say so in the closing commit.
- **Parallel agents** are moving test keys to `testing.dart` (quiz_app
  CLAUDE.md). Fakes and the robot change in L01, L05 and L07–L11, so
  coordinate through the issues.

## Not in this plan

- New features. The counts under «Qué preguntas salen» (L04) are the only
  user-visible change, and they are what started this plan.
- Replacing fakes with in-memory Drift, generated state classes (A07), or
  analytics as a repository.
