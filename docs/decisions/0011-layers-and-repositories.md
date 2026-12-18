# ADR 0011: Layers and repositories

- Status: Accepted (applied in phases: [REPOSITORY_LAYERS_PLAN.md](../../plans/archive/REPOSITORY_LAYERS_PLAN.md))
- Scope: every package between the data sources and the BLoCs: persistence,
  search, the bundled question bank, and how features reach them
- Date: 2026-12-09

## Context

BLoCs and Cubits received *stores* (`QuestionProgressStore`,
`ExamPresetStore`, `SettingsStore`), *searches* (`QuestionSearch`,
`GlossarySearch`) and loader functions (`LoadQuestionCatalog`,
`LoadGlossary`). Each store was an interface bundled with its Drift or
shared-preferences implementation, and `QuestionProgressStore` covered two
domains: answers and progress, and simulacros. Some rules lived outside any
of them: `AppDependencies` cached the catalog, loaded the glossary with it and
started search indexing, and a few pages read a store themselves. Only home
received the catalog loader, so every other page needed the catalog passed by
constructor, and the preset editor, opened from Settings, couldn't get it.

## Decision

The apps follow the four layers of the
[Very Good Ventures architecture](https://engineering.verygood.ventures/architecture/architecture/).
A layer only uses the one directly below it.

| Layer | Holds | Uses |
| --- | --- | --- |
| Data | Clients for one source each: the Drift databases, shared preferences, the bundled assets. No domain rules. | Third-party packages, `quiz_questions`, `dart_kit` |
| Repository | One package per domain. Composes data clients, applies the domain's rules, exposes domain models. No Flutter imports, and no other repository. | Data clients, `quiz_questions`, `dart_kit` |
| Business logic | The BLoCs and Cubits of a feature, which compose one or more repositories. | Repositories |
| Presentation | Pages, views and widgets. A page creates its BLoCs and injects repositories from the context; it never calls a repository itself. | BLoCs |

The repositories, one per domain:

| Repository | Domain |
| --- | --- |
| `QuestionBankRepository` | The bank's content: questions and glossary, loaded once |
| `StudyProgressRepository` | Answers, lifetime progress, answer history, which questions are answered or still failed |
| `ExamRepository` | Simulacros: the one in progress and the saved results |
| `ExamPresetRepository` | Presets and the last one used |
| `SettingsRepository` | Device preferences |
| `SearchRepository` | Finding questions and glossary terms, and indexing them |
| `AnalyticsRepository` | What the apps count: the event catalog, the screens, consent and the `app` tag, over an `AnalyticsClient` (PostHog) |
| `AuthenticationRepository` | The current account, sign-in, sign-out and ID tokens through an injected `AuthenticationClient`. Session limits and purchases stay separate. |
| `AccountSessionRepository` | Per-account server sessions (sign-ins on a device, not practice sessions), replacement choices, device history, activity reporting and revocation. A shared installation key survives account changes. |
| `EntitlementRepository` | What the user may use under the app's policy, what they bought and the uses of limited features ([ADR 0012](0012-entitlement-repository.md)) |

Analytics is a repository too (2026-12-10): `AnalyticsRepository` holds the
rules every provider must follow, so the provider is a data client
(`posthog_analytics_client`) that knows names and properties, not events.

A repository defines its client interface. External SDK implementations
live in [`packages/clients/`](../../packages/clients/). App shells select
the implementation and inject it into the repository. Generated API clients
stay with their service in [`services/api/client/`](../../services/api/client/).

Rules for how they are built:

1. **Names.** The repository layer says *Repository*; *Store* is retired as
   each store is replaced. Each repository is its own package,
   `packages/repositories/<domain>_repository`. They are shared packages
   (ADR 0005): no product prefix, and no product package among their
   dependencies.
2. **One package per repository**, so a repository can't import another: the
   `depend_on_referenced_packages` lint rejects an import its pubspec doesn't
   declare. A repository whose data client is a Flutter plugin
   (`settings_repository` over shared preferences) is a Flutter package for
   that dependency alone; its code still imports no Flutter.
3. **Shared models.** A model used by more than one repository
   (`QuestionAnswerRecord`, `ExamResultSettings`) lives in the data client
   package, or in `quiz_questions` when it is pure question domain. The rest
   moves with its repository.
4. **One transaction across two domains.** Repositories that share the quiz
   database share its transactions: Drift runs a write made inside another's
   transaction on the same database as part of it. `ExamRepository` offers
   `recordExamAnswer(attempt, recordAnswer: …)`, which opens a transaction,
   runs the given write and saves the attempt. `PracticeBloc` passes
   `() => studyProgress.recordAnswer(answer)`. Neither repository imports the
   other, the rule of how progress updates stays in `StudyProgressRepository`,
   and a failure undoes both, as ADR 0009 requires
   (`drift_exam_repository_test.dart`). No DAOs are needed.
5. **Work across repositories belongs to a BLoC.** «Reiniciar progreso»
   calls both `StudyProgressRepository.clear` and `ExamRepository.clear`; each
   is idempotent, so a partial failure is retried by the user. The draw counts
   of the preset editor combine the bank and the progress in a Cubit.
6. **Search indexing starts in the BLoC that loads the bank** (`HomeBloc`),
   in the background, because `SearchRepository` can't use
   `QuestionBankRepository`. Until `SearchRepository` exists, `HomeBloc`
   indexes through `QuestionSearch` and `GlossarySearch`.
7. **Tests** replace repositories with fakes in `quiz_app_test`, as they did
   stores. A repository built only on functions or clients, like
   `QuestionBankRepository`, is tested with fake clients and needs no fake of
   its own.

## Alternatives considered

- **Keep stores and searches, only providing the catalog loader through the
  context**: rejected. It fixes the editor but leaves rules in `app/`, two
  domains in one store, and pages that read stores.
- **One `quiz_repositories` package**: rejected. Nothing would stop one
  repository from importing another.
- **A repository that combines the bank and the progress** (draw counts,
  draw history): rejected. Combining repositories is what the business layer
  is for, and a repository may not use another.
- **The `quiz_` prefix for repository packages**: rejected in favor of
  `<domain>_repository`, which names the layer. Both are shared for
  `tool/packages.sh`, which only looks for product prefixes.

## Consequences

- The stores are gone: `quiz_persistence` was split into `quiz_database` and
  the repositories (L06–L09).
- Pages read a repository only to create a BLoC. What several screens share
  goes through a Cubit the app provides: the simulacro in progress
  (`PendingExamAttemptCubit`) and the glossary (`GlossaryTermsCubit`).
- `quiz_search` is a data client: `SearchRepository` owns its two indexes and
  makes them match the content before every search.
- `quiz_app`'s `test/src/app/layers_test.dart` fails when a file outside
  `lib/src/app/` imports a data client or calls a repository read from the
  context.
- `QuizApp` provides each repository with `RepositoryProvider`, and
  `AppDependencies` owns and closes it, like the stores (feature state never
  closes an injected repository).
- `AppDependencies` composes and owns; it holds no domain rules.
- The web shell supplies an optional authentication client factory.
  `runQuizApp` creates the repository after Flutter initialization and passes
  it to `AppDependencies`. When available, `QuizApp` provides it by value.
  Authentication can be absent while anonymous study remains available.
  The provider owns its session and disposing the widget tree leaves it intact.
  When configured, one app-wide `AccountStatusCubit` waits for the restored
  identity before requesting anonymous sign-in on a signed-out event.
  This also returns the learner to a guest session after signing out.
  Settings offers sign-out only for non-anonymous users and allows retrying
  failed guest sign-in. Local study remains available throughout.
- **The composition root opens the data clients.** `AppDependencies`
  (`quiz_app`'s `app/`) opens the quiz database, gives it to every
  repository of the user's data, and closes it after them; they don't own
  it. Only repositories, `quiz_search` (for `openDatabaseFile`) and
  `quiz_app` may depend on `quiz_database`, and in
  `quiz_app` only `lib/src/app/` may import it. `tool/packages.sh`
  (`pm_may_use_database`, `pm_check_database_imports`) fails the gate
  otherwise.
- Each repository package has its own tests. `quiz_app` tests use fakes or
  repositories over fake clients.
- Tests: `question_bank_repository_test.dart` (caching, retry, glossary),
  `home_bloc_test.dart` (indexing after the catalog loads),
  `exam_draw_counts_cubit_test.dart` (the bank and the progress combined in a
  Cubit) and `exam_setup_cubit_test.dart` (the draw reads the progress in the
  Cubit, not the page).

## Related code

- [`question_bank_repository/`](../../packages/repositories/question_bank_repository/)
- [`settings_repository/`](../../packages/repositories/settings_repository/)
- [`exam_preset_repository/`](../../packages/repositories/exam_preset_repository/)
- [`study_progress_repository/`](../../packages/repositories/study_progress_repository/)
- [`exam_repository/`](../../packages/repositories/exam_repository/)
- [`search_repository/`](../../packages/repositories/search_repository/)
- [`analytics_repository/`](../../packages/repositories/analytics_repository/)
- [`authentication_repository/`](../../packages/repositories/authentication_repository/)
- [`entitlement_repository/`](../../packages/repositories/entitlement_repository/)
- [`layers_test.dart`](../../packages/quiz_app/test/src/app/layers_test.dart)
- [`quiz_database/`](../../packages/quiz_database/)
- [`tool/packages.sh`](../../tool/packages.sh): `pm_may_use_database`,
  `pm_check_database_imports`
- [`app_dependencies.dart`](../../packages/quiz_app/lib/src/app/app_dependencies.dart)
- [`quiz_app.dart`](../../packages/quiz_app/lib/src/app/quiz_app.dart)
- [`home_bloc.dart`](../../packages/quiz_app/lib/src/home/bloc/home_bloc.dart)
- [`exam_draw_counts_cubit.dart`](../../packages/quiz_app/lib/src/exam_presets/cubit/exam_draw_counts_cubit.dart)
- [`REPOSITORY_LAYERS_PLAN.md`](../../plans/archive/REPOSITORY_LAYERS_PLAN.md)
