---
status: active
updated: 2026-12-04
issue: "#15 (D01–D05), #16 (D06–D18)"
---

# Plan: design refresh ("Clínico")

Move both apps from the default Material look to a sober, mostly white style
for adult professionals. The product owner approved the direction on
2026-12-03, from the mocks in [design_refresh/](design_refresh/). They
especially liked the buttons, the text and its spacing, the onboarding step
indicator, the question layout, the end-of-session screen and the home list
(Repasar fallos, Simulacro, Historial).

The work starts in `ui_kit` (tokens, then components), so most of the new look
reaches every screen before any screen is rewritten. On 2026-12-03 the product
owner asked to do Phases 1 and 2 first and to leave new features, such as the
home percentage, for later.

**Progress:** D01–D18 are done (#15, #16). D20–D28 are done without new
features (2026-12-04): every screen uses the new components and layout, with
the same data and actions as before. Home shows the number of correct
questions (not a percentage) and keeps its three actions as list rows; the
navigator stays a drawer, restyled. D19 and D29 are done too (2026-12-04).
Still open: the product changes P01–P05.

## 1. Goals and non-goals

Goals:

- One look for every app. Only the brand accent and the optional
  illustrations differ per app (ADR 0007).
- Every step is shippable: the app keeps working and every test keeps passing
  after each item.
- Accessible by default: text roles meet WCAG AA, layouts survive the
  `large_text` viewport, and touch targets stay at least 44 px.

Non-goals:

- No dark theme yet. The tokens must not rule it out.
- No new features, apart from the product changes listed in §6, which each
  need their own approval.
- No navigation changes beyond the question navigator (P04).

## 2. The style

| Aspect | Rule |
| --- | --- |
| Background | Pure white. No shadows, no elevation, no tinted cards. |
| Separation | 1 px warm hairlines (`#E6E4DF`) and spacing. Lists are rows with inset hairlines, not cards. |
| Muted fill | Paper (`#F7F6F2`), taken from the illustrations: icon badges, segmented control, small chips. |
| Text | Graphite ink (`#1F2328`) and muted (`#656B71`). No uppercase, no letter-spaced labels except question codes. |
| Accent | One brand color for primary buttons, mastered questions, the correct answer and selection. SCS: teal `#2E6E72`, from the illustrations. |
| Status | "Por repasar" is ochre (`#B0692A`), only for marks (dots, bars, icons). Its text uses `#8F5420`. A wrong answer is brick (`#B3473A`), and only appears on answers. |
| Shape | Controls and cards 10 px radius, dialogs 14, sheets 16, pills fully round. Buttons 50 px tall. |
| Type | Inter, bundled in `ui_kit` (OFL). Three weights: 400, 500, 600. Headings are semibold with tight tracking. |
| Illustrations | Hand-drawn pencil art, used only in calm moments: onboarding, home, end of session, empty states. Never on question screens. Apps without illustrations get the same layouts without them. |

Contrast on white, measured: ink 15.8, muted 5.4, teal 5.9, brick 5.4,
ochre text `#8F5420` 6.1. Ochre `#B0692A` is 4.3, which is too low for small
text, so it is used only for marks (3:1 is the minimum there).

### Type scale

| Token | Size / weight / line height | Use |
| --- | --- | --- |
| `display` | 52 / 600 / 1.2, tracking −2 % | The home %, the exam score |
| `title` | 27 / 600 / 1.2, tracking −2 % | Page titles, onboarding, end of session |
| `heading` | 21 / 600 / 1.3, tracking −2 % | Question text, dialog titles, empty states |
| `bodyLarge` | 15.5 / 400 / 1.45 | Explanatory paragraphs |
| `body` | 15 / 400 / 1.4 | Answer text, row titles (500) |
| `label` | 13 / 500 / 1.3, muted | Section labels, legends, subtitles (400) |
| `code` | 12.5 / 600 / 1.3, tracking +0.6, muted | Question codes |

## 3. Mocks

Rendered with Flutter at 400×860 (the tablet one at 1100×760), using real
question text. They show the target; the components in §5 decide the exact
values.

| | | | |
| --- | --- | --- | --- |
| <img src="design_refresh/01_bienvenida.png" width="180"><br>01 Bienvenida | <img src="design_refresh/02_inicio.png" width="180"><br>02 Inicio | <img src="design_refresh/03_pregunta.png" width="180"><br>03 Pregunta | <img src="design_refresh/04_fin_sesion.png" width="180"><br>04 Fin de sesión (P03) |
| <img src="design_refresh/05_inicio_vacio.png" width="180"><br>05 Inicio, sin progreso | <img src="design_refresh/06_inicio_simulacro_pausado.png" width="180"><br>06 Inicio, simulacro en pausa | <img src="design_refresh/07_nuevo_simulacro.png" width="180"><br>07 Nuevo simulacro | <img src="design_refresh/08_simulacro.png" width="180"><br>08 Simulacro |
| <img src="design_refresh/09_navegador.png" width="180"><br>09 Navegador (P04) | <img src="design_refresh/10_salir_simulacro.png" width="180"><br>10 Salir del simulacro | <img src="design_refresh/11_resultado_simulacro.png" width="180"><br>11 Resultado | <img src="design_refresh/12_historial_simulacros.png" width="180"><br>12 Historial: simulacros |
| <img src="design_refresh/13_historial_respuestas.png" width="180"><br>13 Historial: respuestas | <img src="design_refresh/14_historial_vacio.png" width="180"><br>14 Historial vacío | <img src="design_refresh/15_busqueda.png" width="180"><br>15 Búsqueda | <img src="design_refresh/16_ajustes.png" width="180"><br>16 Ajustes |
| <img src="design_refresh/17_plantillas.png" width="180"><br>17 Plantillas | <img src="design_refresh/18_editar_plantilla.png" width="180"><br>18 Editar plantilla | <img src="design_refresh/19_error_carga.png" width="180"><br>19 Error de carga | <img src="design_refresh/20_pm_inicio.png" width="180"><br>20 pm_app: inicio |
| <img src="design_refresh/21_pm_pregunta.png" width="180"><br>21 pm_app: pregunta | <img src="design_refresh/22_inicio_tablet.png" width="360"><br>22 Inicio en tablet | | |

The illustrations, with the photographed paper removed (transparent PNG), are
in each app's `assets/illustrations/` (D19).

## 4. Phase 1: foundations in `ui_kit`

Each item changes the whole app at once. Take screenshots before
(`tool/agent/screenshots.sh capture`), compare after, and review every
difference before recapturing.

| ID | Item | Notes |
| --- | --- | --- |
| D01 | **Color roles.** Replace the `UiKitColors` roles with: `background`, `surface`, `surfaceMuted` (paper), `onSurface`, `onSurfaceMuted`, `outline` (hairline), `track`, `accent`, `onAccent`, `accentContainer`, `correct`, `correctContainer`, `incorrect`, `incorrectContainer`, `review` (marks), `reviewText`, `reviewContainer`, `scrim`. Add `UiKitColors.fromAccent(Color)`: fixed neutrals, the accent container mixed from the accent, `correct` defaulting to the accent. Remove `fromSeed`. | Add a test in `ui_kit` that every text role meets 4.5:1 on `background` and every mark role meets 3:1. |
| D02 | **Typography.** `AppTypography` stays until D29, with both weights at 600 (the bundled maximum). Bundle Inter 400/500/600 and its OFL license in `ui_kit` (`fonts:` in its pubspec, used with `package: 'ui_kit'`). Add `UiKitTypography` with the scale in §2 to `UiKitThemeData`, replacing `AppTypography`. | `flutter_test_kit`'s `loadAppFonts` must also load package fonts, or every screenshot draws boxes. Keep it generic: pass the font paths in. |
| D03 | **Shape and spacing.** Done by extending `AppLayout` instead of replacing it (33 uses of `pageHorizontalInset` stay), plus `AppSpacing`. Planned: replace `AppLayout` with radius tokens (control 10, dialog 14, sheet 16, pill), `hairline` 1, a spacing scale (4, 8, 12, 16, 20, 24, 28, 32), the page inset 20 and a minimum control height of 50. | |
| D04 | **Material theme from the tokens.** `material_theme.dart` derives a white, flat theme: scaffold, `AppBar` (no tint, no elevation, title from `heading`), `Divider`, filled, outlined and text buttons (radius 10, height 50), `ListTile`, `Switch`, `TabBar`, chips, `InputDecoration`, dialogs, bottom sheets, `SnackBar` and progress indicators. | This is the biggest step: the ~70 Material widgets still used in `quiz_app` (12 `ListTile`, 11 `AppBar`, 7 `FilledButton`, …) take most of the new look before any screen changes. |
| D05 | **Brands.** `ScsTheme` takes the teal accent. `PmTheme` takes the accent chosen in Q1 (§8). | Done. pm_app keeps its green `#136F63` (Q1). |

## 5. Phase 2: components in `ui_kit`

Each component follows `packages/ui_kit/CLAUDE.md`: widget slots, an
`AppFooStyle` with `of`/`merge`, a theme property, a story and a test. Each one
already has at least two uses in the mocks, as ADR 0006 requires.

| ID | Component | Replaces / used by |
| --- | --- | --- |
| D06 | `AppButton`: primary, secondary (outlined), quiet (text) and danger looks as styles; leading and trailing icon slots; 50 px. | `FilledButton`, `OutlinedButton` and `TextButton` everywhere. |
| D07 | `AppTopBar`: leading, title or center slot, actions, optional bottom slot (the thin progress bar). | The 11 `AppBar`s. |
| D08 | `AppProgressBar`: segments of value and color, with a minimum visible width so that 1 of 4,475 still shows; height in the style. | Home, practice, exam, result, paused card. Fixes today's invisible home bar. |
| D09 | `AppStepIndicator`: dots, with the current one as a 22 px pill. | Onboarding. |
| D10 | `AppListRow` (leading, title, subtitle, trailing, chevron) and `AppListSection` (label, rows, inset hairlines). | The 12 `ListTile`s and 12 `Divider`s: home, settings, presets, history, result, search. |
| D11 | Restyle `AppStatusBadge` as the 38 px muted circle with an icon. | Home rows, paused card, answer marks. |
| D12 | `AppStat`: a marker (dot), a label and a value; boxed or plain in the style. | Home legend, end of session, result. |
| D13 | `AppChoiceTile`: marker, content, trailing, and a state (`idle`, `selected`, `correct`, `incorrect`) as a parameter, with the colors per state in the style. | Answer options, simulacro setup presets. |
| D14 | `AppSwitch`. | Settings, preset editor. |
| D15 | `AppSegmentedControl`. | History tabs (replaces `TabBar`); the answer filter. |
| D16 | `AppTextField` and `AppNumberStepper`. | Search, preset editor. |
| D17 | `AppSheet` (bottom sheet with a handle), and `AppConfirmDialog` with stacked actions: a primary, an optional extra (danger) action and cancel. | Question navigator (P04), exit simulacro (3 actions), reset progress. |
| D18 | Restyle `AppSurface` (white, hairline, 10), `AppBanner` (inline, no fill, for answer feedback), `AppPill`, `AppLoadingIndicator`. Give `AppMessagePanel` an optional illustration slot, a title and actions. | Paused card, feedback, empty and failure states. |

## 6. Phase 3: screens in `quiz_app`

One screen per change. Keep every `ValueKey` that tests and `QuizAppRobot` use.
Update the screenshot journeys when a screen gains a state.

| ID | Screens (mocks) | Notes |
| --- | --- | --- |
| D19 | **Done 2026-12-04.** **Illustrations in the configuration.** Add an optional `QuizAppIllustrations` to `QuizAppConfiguration` (home, end of session, empty history; onboarding keeps `OnboardingContent.illustrationBuilder`). SCS ships the three PNGs; pm_app ships none. | ADR 0007 note: optional per app, and every layout must work without them. |
| D20 | Onboarding (01) | Step indicator, illustration per step, bottom button. |
| D21 | Home (02, 05, 06, 20, 22) | Hero % and progress bar, legend, primary action, "Más formas de estudiar" list, paused card. Two columns on wide screens. Fixes today's fixed-width stat tiles, which break words with large text (true before the refresh too). |
| D22 | Practice (03, 21) | Top bar with count and thin progress, code, question as `heading`, choice tiles, inline feedback, footer. |
| D23 | Simulacro setup, exam, exit dialog (07, 08, 10) | |
| D24 | Exam result / `PracticeSummaryPage` (11) | Score as `display`, segmented bar, answer list with marks. |
| D25 | History (12, 13, 14) | Segmented control, quieter trend chart with the pass line, result rows, answer filter, empty state. |
| D26 | Search (15) | Field in the top bar; highlights in `reviewContainer`. |
| D27 | Settings, presets, preset editor, credits, reset dialog (16, 17, 18) | Sections with labels; the destructive action in its own "Tus datos" section. |
| D28 | Load failure and remaining empty states (19) | `AppMessagePanel` with an icon or an illustration. |

### Product changes shown in the mocks

These change behavior, so each needs the product owner's approval, tests, and
an ADR or decision-log entry. Visual items do not wait for them: until one is
approved, the screen keeps today's behavior in the new style.

| ID | Change | What it touches |
| --- | --- | --- |
| P01 | Home's primary button "Continuar practicando" starts pending practice; with no pending questions, review; with neither, a simulacro. | Home; decision log. |
| P02 | Home's "Historial" row shows the latest simulacro score ("Último simulacro: 22 de 30"). | `HomeData` needs the latest exam result. |
| P03 | An end-of-session screen for practice and review (04): questions answered, time, correct, new for review, and an illustration. Today only simulacros reach a summary. | ADR 0003 (completion destination), `PracticeSessionConfiguration`. When it shows (on completion, or on leaving after at least one answer) is the open question Q3. |
| P04 | The question navigator becomes a bottom sheet with a number grid (09) instead of a drawer. | Practice view, `QuizAppRobot`. |
| P05 | Shorter copy: "Simulacro con estas" in search, "Empezar simulacro" in setup. | `app_es.arb`. |

## 7. Phase 4: cleanup

| ID | Item |
| --- | --- |
| D29 | Done 2026-12-04: `AppTypography` and the unused string `questionsInBank` removed; the last `ListTile`s and `SwitchListTile`s moved to `AppListRow` and `AppSwitch`; no `Theme.of` left in `quiz_app`; the Material theme keeps only the widgets still used; Inter's license registered by `UiKitApp`; ADR 0006, `ui_kit`'s README and CLAUDE.md updated; `plans/design_refresh/illustrations/` deleted. Kept on purpose, themed: `TextFormField` (form validation), `FilterChip` and `ChoiceChip`, `ExpansionTile`, the question drawer and snack bars. |

## 8. Open questions

| # | Question | Default if not answered |
| --- | --- | --- |
| Q1 | pm_app's accent: keep today's green `#136F63` (very close to the SCS teal, so the two apps would look alike), or the blue `#1F4E79` in mocks 20–21? | **Decided 2026-12-04: green stays.** |
| Q2 | Should the correct answer use the accent (as in the mocks), or stay green in every app? | The accent. |
| Q3 | P03: should practice sessions get an end-of-session screen, and when should it show? | Not built until approved. |
| Q4 | Inter as the font for both apps? | Inter. |

## 9. Verification

- After every item: `fvm exec ./tool/verify.sh --changed`, and `--only ui_kit
  --only quiz_app --only widgetbook` for component items.
- Phase 1 and 3 items: compare screenshots and review every difference,
  including `large_text` and `tablet`.
- The contrast test from D01 runs in the gate.
- Before calling Phase 3 done: run both apps in Chrome (`run-app` skill) and
  check onboarding, home, a practice session, a simulacro, history and
  settings.

## 10. Risks

- **Screenshot churn.** Every Phase 1 item changes almost every screenshot.
  Recapture straight after reviewing, so later diffs show only the next change.
- **Fonts in tests.** Without D02's test font loading, goldens draw boxes. Land
  the font and its loading in the same change.
- **Material leftovers.** Until D06–D18 replace them, Material widgets get their
  look from D04's theme, so small differences from the mocks are expected.
- **Robot finders.** Finders by widget type break when the widget changes
  (`FilledButton` → `AppButton`). Prefer keys and text, and fix finders in the
  same change.

## 11. Illustrations

The product owner draws them; the paper is removed and each is scaled to 720
px (transparent PNG). They live in each app's `assets/illustrations/`, which
only that app bundles, and reach the screens through
`QuizAppConfiguration.illustrations` (D19). A screen without one shows its
icon.

How to draw new ones: the same hand-drawn style, one object, no people, no
text and no logos; square, at least 1024 px, light from the top left. To add
one: `python3 tool/agent/prepare_illustration.py drawing.jpeg --name pallet`,
check the PNG in `build/illustrations/`, copy it to the app's
`assets/illustrations/` and run `fvm exec ./tool/regen.sh <app>`.
`scs_exam_paper` was left out because its header looks like the Servicio
Canario de la Salud's logo, which the app must not use. The onboarding's
`exam_paper.png` (both apps) is that drawing with the emblem painted over in
the paper's color before removing the paper (2026-12-04).

### Preguntas SCS Enfermería (all done)

| File | Object | Where |
| --- | --- | --- |
| `exam_paper.png`, `television_no_ads.png`, `clipboard_tilted.png` | Exam sheet without emblem, turquoise television showing a crossed-out "Ad", tilted clipboard | Onboarding steps 1–3, cross-fading |
| `stethoscope.png`, `pen.png`, `mug.png` | Stethoscope, pen, mug | Not used since the onboarding went to three pages (2026-12-04) |
| `clipboard.png` | Clipboard | Home, next to the progress |
| `file_box.png` | Box of index cards | Empty simulacro history |
| `magnifier.png` | Magnifying glass | Search, before searching and with no results |
| `plaster.png` | Plaster | Load failure |
| (not used yet) | Mug, top view and with coffee | End of session (P03), if approved |

### Preguntas Mercancías

The onboarding uses still illustrations, cross-fading, like SCS (2026-12-04).

| File | Object | Where | Status |
| --- | --- | --- | --- |
| `truck_keys.png` | Truck keys | Empty simulacro history | Done |
| `traffic_cone.png` | Traffic cone | Load failure | Done |
| `pallet.png` | A wooden pallet | Home | Done |
| `road_map.png` | A folded road map | Search | Done |
| `television_no_ads.png` | A green television showing a crossed-out "Ad" (SCS has a turquoise one) | Onboarding step 2 | Done (the "Ad" pictogram is an approved exception to the no-text rule) |
| `exam_paper.png` | An exam sheet, the coat of arms blanked out of `exam_paper_spain.jpeg` | Onboarding step 1 | Done (a redraw with ticked boxes and a red "APTO" stamp would replace it) |
| (placeholder) | An exam sheet with ticked boxes and a pencil | Onboarding step 3 | To draw |
| `thermos.png` | A thermos and a cup | End of session (P03), if approved | To draw |
