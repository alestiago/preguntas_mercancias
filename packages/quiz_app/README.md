# quiz_app

The study app that every product shares: presentation, feature state,
navigation, localization, and composition of the question and persistence
packages. A product provides a `QuizAppConfiguration` and calls `runQuizApp`:

```dart
void main() => runQuizApp(pmConfiguration);
```

This package never depends on a product or on a question bank.

See the [repository guide](../../README.md) for prerequisites, supported platforms,
question-asset ownership, generation, and the full quality gate.

## Feature map

| Path | Responsibility |
| --- | --- |
| `lib/quiz_app.dart` | Public API for products |
| `lib/component_library.dart` | Widgets shown in Widgetbook |
| `lib/src/app/quiz_app_configuration.dart` | Everything that differs between products |
| `lib/src/app/` | Composition, dependency lifetime, and app-wide widgets built on `ui_kit` |
| `lib/src/onboarding/` | First-launch onboarding pages and the gate that picks onboarding or home |
| `lib/src/home/` | Catalog summary and practice entry points |
| `lib/src/practice/` | Session configuration, eligibility policy, summaries, BLoC state transitions, and practice UI |
| `lib/src/practice_summary/` | Completed simulacro/single-question summary |
| `lib/src/simulacro_setup/` | Chooses the next simulacro: the official exam (locked), a preset or, from a search, all its matches (ADR 0008) |
| `lib/src/exam_attempts/` | The simulacro in progress: its card (home, setup, history), continuing and discarding it, and asking before another replaces it (ADR 0009) |
| `lib/src/exam_presets/` | Simulacro presets: the list in settings and the editor shared with the setup screen |
| `lib/src/history/` | History in two tabs: saved simulacros (reopen a result, with the settings it had) and the bounded, incrementally expanded attempt history (one-question launch) |
| `lib/src/search/` | Question search as you type (by code, prompt, answers or law), with a section filter; opens a result on its own, or starts a simulacro of every match. Backed by `QuestionSearch` from `quiz_search` |
| `lib/src/settings/` | Answer-shuffle preference, simulacro presets entry and progress reset |
| `lib/src/questions/` | Adapter for loading the bank |
| `lib/src/navigation/` | Central page-route construction |
| `lib/l10n/` | Spanish ARB source and generated localization classes |

Pages create feature-specific BLoCs or Cubits. Application-scoped stores are
injected and remain owned by `AppDependenciesOwner`; feature state objects must
not close them. Tests replace those dependencies with `testAppDependencies`
and the fakes of `quiz_app_test`.

## State and event conventions

- Session kind and completion behavior come from `PracticeSessionConfig`; do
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
