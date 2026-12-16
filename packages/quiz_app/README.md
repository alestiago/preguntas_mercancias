# quiz_app

The study app that every product shares: presentation, feature state,
navigation, localization, and composition of the question and persistence
packages. A product provides a `QuizAppConfiguration` and calls `runQuizApp`:

```dart
Future<void> main() => runQuizApp(pmConfiguration);
```

This package never depends on a product or on a question bank.

The optional `authenticationClient` factory runs after the Flutter binding
is ready. `AppDependencies.authenticationRepository` is null if the app skips
authentication, its provider fails to start or initialization exceeds ten seconds.
With a configured repository, `AccountStatusCubit` watches the restored
user from startup. A signed-out event starts a guest session in the
background. **Ajustes → Cuenta** shows the profile or guest status and
offers sign-out for regular accounts. A failed guest request can be retried
there. The section is hidden without a repository. Closing dependencies
leaves the provider's sign-in state alone.

See the [repository guide](../../README.md) for prerequisites, supported platforms,
question-asset ownership, generation, and the full quality gate.

## Feature map

| Path | Responsibility |
| --- | --- |
| `lib/quiz_app.dart` | Public API for products |
| `lib/component_library.dart` | Widgets shown in Widgetbook |
| `lib/src/app/quiz_app_configuration.dart` | Everything that differs between products |
| `lib/src/app/` | Composition, dependency lifetime, and loading the bank's assets |
| `lib/src/shared/` | Helpers several features use: state helpers (`state/`), widgets (`widgets/`), exam settings text and time formatting |
| `lib/src/onboarding/` | First-launch onboarding pages and the gate that picks onboarding or home |
| `lib/src/tips/` | The study tip page (`StudyTipView`) and its model. Each app lists its tips in `QuizAppConfiguration.studyTips`. Not reachable in the app yet ([plan](../../plans/STUDY_TIPS_PLAN.md)) |
| `lib/src/home/` | Catalog summary and practice entry points |
| `lib/src/section_selection/` | Before pending or review practice in a bank with several sections: every section or one, with each one's progress, followed live |
| `lib/src/glossary/` | A question's prompt with its glossary terms underlined (`QuestionPrompt`), the sheet with a term's definition and source, and the Glosario page (every term A–Z, and search through `GlossarySearch`), opened from its own section in settings when the bank has terms (ADR 0010) |
| `lib/src/practice/` | Practice and simulacro sessions: the model (`session/`), how a session starts (`launch/`), its result and summary page (`summary/`), the BLoC and the UI |
| `lib/src/exam_setup/` | Chooses the next simulacro: the official exam (locked), a preset or, from a search, all its matches (ADR 0008) |
| `lib/src/exam_attempts/` | The simulacro in progress: its card (home, setup, history), continuing and discarding it, and asking before another replaces it (ADR 0009) |
| `lib/src/exam_presets/` | Simulacro presets: the list in settings and the editor shared with the setup screen (size, feedback, which questions come out and the points of each answer) |
| `lib/src/history/` | History in two tabs: saved simulacros (reopen a result, and read the settings it followed in `ExamResultSettingsPage`) and the bounded, incrementally expanded attempt history (one-question launch) |
| `lib/src/search/` | Question search as you type (by code, prompt, answers or law), with a section filter; opens a result on its own, or starts a simulacro of every match. Backed by `QuestionSearch` from `quiz_search` |
| `lib/src/premium/` | `PremiumSheet`: shown when the user tries a feature they have no more of; says why, what Premium gives and its price, and buys it (ADR 0012) |
| `lib/src/settings/` | Answer-shuffle preference, simulacro presets entry and progress reset |
| `lib/src/navigation/` | Central page-route construction |
| `lib/l10n/` | Spanish ARB source and generated localization classes |

Pages create feature-specific BLoCs or Cubits. Application-scoped repositories
and stores are injected and remain owned by `AppDependenciesOwner`; feature
state objects must not close them. Repositories replace the stores in phases
([ADR 0011](../../docs/decisions/0011-layers-and-repositories.md)): the
question bank is `QuestionBankRepository`. Tests replace those dependencies with `testAppDependencies`
and the fakes of `quiz_app_test`.

## State and event conventions

- Code says "exam" (`ExamSetupPage`, `PracticeMode.exam`); "simulacro" is
  only for what the user sees: strings, localization keys and widget keys.
- A feature keeps its Blocs in `bloc/` and its Cubits in `cubit/`. Helpers
  that more than one feature uses go in `lib/src/shared/`, not `app/`, which
  holds only composition.
- Loading, failure and data states use `AsyncState` (`dart_kit`), and views
  show them with `AsyncStateView`. An empty list is data, not its own state.
- Shared state helpers live in `lib/src/shared/state/`: `PagedListCubit` for a
  list watched a page at a time, `StreamWatching` for a Cubit that follows one
  stream, and `ActionCubit` for one-shot actions such as a save or a reset.

- Session kind and completion behavior come from `PracticeSessionConfiguration`; do
  not add another boolean mode flag.
- Lifetime question eligibility comes from `PracticeQuestionPolicy`; session
  answer status is a separate concept.
- Answer identity remains canonical even when the displayed order is shuffled;
  use `QuestionAnswerPresentation` for display mappings.
- Async loads carry a session/read generation. Completion from an older
  generation is intentionally ignored so it cannot overwrite newer state.
- Duplicate answer taps, navigation during an answer write, retries outside a
  failure state, and duplicate progress-reset requests are intentional no-ops.
  These guards protect persistence and state ordering rather than representing
  unfinished handlers.

The product behavior behind retries, progress, and completion is recorded in
[`docs/decisions`](../../docs/decisions/).

## Localization

Edit `lib/l10n/app_es.arb`, then regenerate from this directory:

```sh
fvm flutter gen-l10n
```

Both `app_localizations.dart` and `app_localizations_es.dart` are generated and
checked in. User-facing feature labels and recoverable errors belong in the ARB
file rather than inline string literals.

## Test and analyze

```sh
fvm flutter analyze --no-pub
fvm flutter test --no-pub --test-randomize-ordering-seed=random
```

Use `test/helpers/pump_app.dart` for localized/theme-aware widget tests, fresh
builders from `test/fixtures`, and controlled fakes for ordering or failure
scenarios. Keep full-app tests for journeys that cross feature boundaries.

The root `fvm exec ./tool/verify.sh` command remains the required final check.
