---
status: active
updated: 2026-12-08
issue: "#1 (O01), #2 (O02), #3 (O03), #5 (O04, superseded by O05)"
---

# Plan: first-launch onboarding

A short, skippable sequence of pages shown on first launch. It tells someone
preparing the exam what they get from the app: better odds of passing, no ads,
and simulacros to arrive confident. After that the user lands on home.

## 1. Goals and non-goals

Goals:

- A new user understands in under 30 seconds what the app contains and how to
  study with it.
- Onboarding shows once. It is never a gate: the user can skip it, and a
  storage failure must never keep them out of the app.
- In debug builds, a developer can replay it from Settings to test it.

Non-goals:

- No account, no permissions, no data collection. The app stays offline.
- No configuration steps (such as picking sections or setting a daily goal),
  except the answer-shuffle choice on the last page (O07, §2).
- No mascot and no animation. Each page has one still, hand-drawn
  illustration, and they cross-fade while the pages slide, the same in every
  app (O05, §4 "Illustration"). The product owner chose a sober look for adult
  professionals over characters or cartoon art.

## 2. Content (Spanish)

Three pages, one benefit each. The product owner approved this copy on
2026-12-04; it replaces the four feature pages of 2026-11-06. Many users skip
after the first page or two, so those carry the outcome (passing) and what
sets the app apart (no ads). No page mentions price or anything a future paid
tier might hold, so every claim stays true for every user.

| # | Benefit | Title | Body | Illustration |
| --- | --- | --- | --- | --- |
| 1 | Better odds of passing (review loop: ADR 0001, ADR 0002) | Aumenta tus opciones de aprobar | Prepara el examen de mercancías con las 4000+ preguntas oficiales del **Ministerio de Transportes**. | `exam_paper.png`: an exam sheet with no emblem (to redraw: ticked boxes and a red "APTO" stamp in the header) |
| 2 | No ads, private, offline | Sin anuncios | Nada interrumpe tu estudio. Sin registro y sin conexión: tus datos se quedan en tu móvil. | `television_no_ads.png` |
| 3 | Exam readiness | Llega al examen con confianza | Haz simulacros de 30 preguntas como en el examen y mira cómo sube tu nota. | Placeholder (to draw: an exam sheet with ticked boxes) |

After the benefit pages, every app shows one more page (O07), whose text is
shared (`app_es.arb`) and only its illustration comes from the app
(`OnboardingContent.answerShuffleIllustration`):

| # | Purpose | Title | Body | Control |
| --- | --- | --- | --- | --- |
| 4 | Answer-shuffle preference | ¿Mezclamos las respuestas? | Así aprendes la respuesta, no su posición. Puedes cambiarlo en Ajustes. | The Settings switch: "Mezclar las respuestas", subtitle "Recomendado" |

The switch shows the saved preference (on by default) and saves each change
at once through `SettingsBloc`, so Settings shows the same value. "Saltar"
never reaches this page: skipping keeps the default. The page must fit below
the band on a phone, so its body stays at two lines; a longer body or a second
control pushes the switch off screen (checked with the
`onboarding_answer_shuffle` screenshots).

Both apps show the same `answer_shuffle.png`: four answer rows, with arrows
moving the answers to other rows. Its letters A–D are a second exception to
the no-text rule (after the "Ad" on the television), because they are the
app's own answer labels, not words.

The SCS app uses the same pages. Its page 1 names its exam and source ("el
examen de Enfermería con las 500+ preguntas oficiales del **Servicio Canario
de la Salud**"),
and page 3 says "preguntas al azar" instead of "como en el examen", because its
simulacro doesn't copy an official format. Its illustrations are the
emblem-free exam sheet, a turquoise television (mercancías has a green one, matching each
app's color) and the tilted clipboard.

Wording choices: page 1 names who publishes the questions, in bold
(`**` markdown in `OnboardingStep.body`), in words only: no emblem (§7, 2026-12-04). The
counts are rounded down ("4000+", "500+") so the copy stays true across bank
editions. "opciones" rather than "probabilidad", with no figures ("el
95 % aprueba") or "a la primera", because nothing measures them. "Con
confianza" rather than "seguro de ti", which would address the user as male.

Controls: a back arrow (tooltip "Atrás") top left on pages 2–3, "Saltar" top
right on pages 1–2, and one full-width main button at the bottom: "Siguiente",
or "Empezar a practicar" on the last page. A page indicator shows where the user is. Swiping works in both directions with touch, mouse and trackpad (Flutter
drags only with touch by default, which breaks swiping on web). The system back
button goes to the previous page before it leaves onboarding.

Every claim must match current behavior. If a claim stops being true (for
example, the question count or the simulacro length), update the copy in the
same change. The simulacro length comes from the bank's `ExamSpecification`;
the question count is a rounded-down lower bound, and each app's configuration
test checks it against the bundled bank.

## 3. Behavior

| Situation | Result |
| --- | --- |
| First launch, flag not set | Onboarding, then home |
| "Saltar" or "Empezar" | Persist `onboardingCompleted = true`, replace the route with home |
| Flag set | Straight to home |
| Settings still loading | `AppLoadingIndicator` (already shown today while settings load) |
| Reading the flag fails | Home. Never block the app on a preferences error. |
| Writing the flag fails | Still go to home. Onboarding may show again on the next launch, which is acceptable. |
| Settings › "Ver introducción" (debug builds only, `kDebugMode`) | Push onboarding. Finishing it pops back to Settings. The flag is not touched. |

There are no existing users yet, so no upgrade behavior is needed. An install
without the flag sees onboarding.

## 4. Architecture

New feature folder, following the feature-first layout:

```text
pm_app/lib/src/onboarding/
  onboarding_page.dart          # route entry; takes an onFinished callback
  onboarding_gate.dart          # picks onboarding or home from SettingsBloc state
  onboarding_steps.dart         # the ordered list of OnboardingStep value objects (l10n getters)
  view/onboarding_view.dart     # PageView, controls, page indicator
  widgets/onboarding_step_view.dart
  widgets/onboarding_page_indicator.dart
  widgets/onboarding_illustration.dart  # each step's illustration, cross-fading (O05)
```

- **State.** The current page index belongs to the `PageController`. It is
  ephemeral UI state, so there is no BLoC for it. Completion is app-wide state
  and goes through `SettingsBloc`.
- **Persistence.** Add the flag to `SettingsStore` in `pm_persistence`, backed
  by shared_preferences key `onboarding_completed` (default `false`). This
  needs no Drift schema change, so ADR 0004 does not apply. Add
  `loadOnboardingCompleted()` and `setOnboardingCompleted(bool)`. No watch
  stream: only the gate reads the flag, and only `SettingsBloc` writes it.
- **SettingsBloc.** `SettingsLoaded` gains `onboardingCompleted`. A new
  `OnboardingCompleted` event emits the completed state first, then writes
  through the store (a failed write goes to `addError`), so the gate always
  moves on.
- **Widgetbook.** `component_library.dart` exports `OnboardingView`,
  `OnboardingStep` and `onboardingSteps`. One use case shows the real flow.
- **Gate.** In `app.dart`, `home:` becomes `OnboardingGate`. It builds
  `HomePage` or `OnboardingPage` from `SettingsBloc` state. Because the
  gate rebuilds when the state changes, completing onboarding needs no
  navigation call.
- **Settings entry point.** In debug builds only (`kDebugMode`), a
  "Ver introducción" list tile pushes `OnboardingPage(onFinished: () => AppNavigator.pop(context))`
  through `AppNavigator`. Release builds don't show it.
- **Illustration (O05, replaces the O04 truck).** Each `OnboardingStep` has
  an optional `illustration` widget, which the app passes from its
  configuration. When any step has one, a full-width band fills the top of the
  screen, behind the status bar and the back and skip buttons. It aims for two
  thirds of the screen height but always leaves 240 for the page text. One
  `OnboardingIllustration` sits in the band, on top of the `PageView` and
  behind `IgnorePointer`, so it stays still while the pages slide and drags
  fall through to the `PageView`. It stacks every step's illustration and sets
  each one's opacity from the fractional `PageController.page`, so they
  cross-fade with the swipe; nothing moves on its own. Each page leaves the
  band's height empty at the top, then shows its title and body at most 320
  wide so the body keeps the title's measure. Until the final art exists, a
  step can pass Flutter's `Placeholder`.

Hotspots touched: `lib/app.dart` (app shell), `app_es.arb`, and the
`SettingsStore` public API (not the schema). Keep each one in a separate,
small item so the PRs rebase easily.

## 5. Items

| ID | Item | Packages | Hotspot |
| --- | --- | --- | --- |
| O01 | `SettingsStore` onboarding flag, shared_preferences implementation, store tests, `FakeSettingsStore` update | `pm_persistence`, `pm_app/test/helpers` | — |
| O02 | Onboarding feature (steps, view, widgets), `SettingsBloc` event and state, `OnboardingGate` in `app.dart`, ARB strings, Widgetbook use cases | `pm_app`, `widgetbook` | `app-shell`, `l10n` |
| O03 | Debug-only Settings › "Ver introducción" | `pm_app` | `l10n` |
| O04 | Shared truck illustration (`OnboardingRoad`), `flutter_svg`, assets, Widgetbook use case. **Superseded by O05** and removed. | `pm_app`, `widgetbook` | — |
| O05 | Benefit-led copy in three pages (§2), "Empezar a practicar", still per-step illustrations shared by every app (§4), `television_no_ads.png` | `quiz_app`, `pm_app`, `scs_preguntas`, `widgetbook` | `l10n` |
| O07 | Answer-shuffle page after the benefit pages (§2), switch saved through `SettingsBloc`, `answerShuffleIllustration` per app, `onboarding_answer_shuffle` screenshots | `quiz_app`, `quiz_app_test`, `pm_app`, `scs_preguntas`, `widgetbook` | `l10n` |
| O08 | Art for the answer-shuffle page: `answer_shuffle.png`, the same in both apps (done 2026-12-09) | `pm_app`, `scs_preguntas` | — |
| O06 | Final art for PM page 3, replacing the placeholder; optionally the "APTO" version of the exam sheet for page 1 in both apps | `pm_app`, `scs_preguntas` | — |

O02 depends on O01. O03 depends on O02. O04 depends on O02 (stacked on O03's branch, which has the latest view).

## 6. Tests

- O01: the default is `false`, a set value persists across instances, and a
  failed write throws. This mirrors the existing answer-shuffle tests.
- O02:
  - `SettingsBloc`: the loaded state carries the flag; `OnboardingCompleted`
    persists and emits; a failed write still emits completed.
  - `OnboardingGate`: shows a loader while settings load, onboarding when the
    flag is unset, home when it is set, and home on a load failure.
  - `OnboardingView`: "Siguiente" advances, swiping advances, "Saltar" and
    "Empezar" finish, the indicator follows the page, and the last page shows
    no "Saltar".
  - Full-app journey: fresh install, then onboarding, "Empezar", then home.
    Relaunching goes straight to home.
- O07: the page comes after the app's steps and shows the saved value; a tap
  on the row or the switch reports the change without finishing; it is
  read-only without a callback. In the full app, the choice is saved and
  survives finishing, skipping keeps shuffling on, and a choice made in a
  replay shows in Settings.
- O03: in debug, the tile pushes onboarding, finishing it returns to Settings,
  and the flag is unchanged. The tile is hidden when the debug check is false.
  Inject the check, so the test doesn't depend on the build mode.

## 7. Product answers (2026-11-06)

1. The copy in §2 is approved as written.
2. There are no existing users, so upgrade behavior is out of scope.
3. Four pages.
4. Use placeholders where the illustrations will go. Art comes later.
   Superseded by O04: one shared truck illustration, no mascot (2026-11-06).
5. Replay from Settings only in debug builds (`kDebugMode`).

### 2026-12-04

1. The onboarding sells benefits, one per page: passing, no ads, confidence
   (§2). Three pages instead of four.
2. Mercancías drops the animated truck for still illustrations, the same as
   SCS. The no-ads page uses the television drawing, which keeps its "Ad"
   pictogram as an exception to the no-text rule for illustrations. Page 3
   shows a placeholder until its art is drawn (O06).
3. Page 1 shows an exam sheet in both apps, with the emblem of the exam's
   body removed (the coat of arms of Spain, the SCS crosses). The apps are not
   official: they say where the questions come from in words, never with an
   institution's emblem or a look-alike, which Google Play treats as implied
   government affiliation.

## 8. Decisions to record in the implementing PRs

- Decision log: the onboarding flag lives in shared_preferences through
  `SettingsStore`, not in Drift. Why: it is a device preference, not study
  data, and it needs no migration.
- Decision log: onboarding never blocks the app. Read or write failures fall
  through to home.
