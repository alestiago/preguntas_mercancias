---
status: active
updated: 2026-12-09
issue: none yet
---

# Study tips

A study tip is a finding about an app's question bank, shown on a page of its
own: an illustration, what kind of tip it is, a title, a body, and the evidence
it rests on. Every tip comes from measuring the bank with
[`quiz_question_analysis`](../packages/question_tooling/quiz_question_analysis/README.md),
whose reports are the source of every figure:

- [Mercancías report](../packages/questions_bank/transporte_mercancias_questions_bank/analysis/pm_260326/report.md)
- [Enfermería report](../packages/questions_bank/scs_enfermero_questions_bank/analysis/enfermero_231130/report.md)

## Done

- `StudyTip` and `StudyTipKind` (`trick`, `myth`, `fact`) in
  `packages/quiz_app/lib/src/tips/`, and `StudyTipView`, the page.
- `QuizAppConfiguration.studyTips`: a `Localized<List<StudyTip>>`, so each app
  builds its tips under its own localizations and a `StudyTip` holds ready
  text. The text is in each app's ARB (`apps/pm_app/lib/src/pm_study_tips.dart`,
  `apps/scs_preguntas/lib/src/scs_study_tips.dart`). The apps' tests check
  that ids differ.
- Widgetbook: `StudyTipView` has one story with sample text and a knob for the
  kind; each app has a scenario with all its tips, one page each
  (`pm_app/lib/src/pmStudyTips`, `scs_preguntas/lib/src/scsStudyTips`).
- Illustrations are placeholders.

## Rules for a tip

- **It rests on the report.** A trick or a myth needs a 95% interval that
  excludes chance (trick) or includes it with at least 100 cases (myth). With
  fewer cases, there is no tip.
- **It says what it rests on**, in its evidence line, with figures.
- **A myth is a tip.** Telling the user that a popular rule doesn't work in
  this bank saves them from using it.
- **Tricks are a last resort.** For mercancías, the exam draws from the same
  bank, so knowing the answer always beats a pattern. The copy says so where a
  pattern is weak.
- **Figures stay in step with the report.** When a bank changes, regenerate its
  report and update the evidence lines that moved.

## Catalog

### Mercancías

| Id | Kind | Claim | Evidence |
| --- | --- | --- | --- |
| `all_correct_option` | trick | "Todas son correctas" is usually the key | 64% of 401 |
| `none_correct_option` | trick | Distrust "Ninguna es correcta" | 11% of 119 |
| `combined_option` | trick | "A y B son correctas" is the key more than half the time | 55% of 248 |
| `absolute_words` | trick | "solo", "únicamente", "siempre", "nunca" are rarely the key | "solo" 6% of 770, "siempre" 14% of 490 |
| `longest_answer` | trick | The longest answer is the key a little more often (weak) | 30% of 2,648 |
| `recurring_options` | trick | In repeated questions, an option that recurs is usually wrong | 19% vs 42%, 109 families |
| `trap_figures` | trick | 50 %, 24 h and 10 % are favourite distractors | 50 wrong vs 5 right, 33 vs 5, 32 vs 6 |
| `twin_questions` | trick | Near-identical questions differ in one deciding detail | 28 pairs |
| `key_figures` | fact | The quantities the exam repeats | Most frequent in keys |
| `key_laws` | fact | Six laws hold a quarter of the bank | 24% of 4,475 |
| `biggest_section` | fact | Gestión comercial y financiera is 1 in 4 | 1,118 of 4,475 |
| `middle_values` | myth | Middle values of numeric answers are not more likely | 57% vs 50%, 121, not significant |
| `shortest_answer` | myth | The shortest answer says nothing | 23% of 2,256 |
| `hedge_words` | myth | "puede", "salvo" don't give the key away | 27% of 976 |
| `similar_options` | myth | Two near-identical options don't hide the key | 47% vs 50%, 463 |
| `answer_letter` | myth | No letter is the key more often | 24–26% each |
| `prompt_words` | myth | Repeating words of the prompt doesn't give the key away | 24% of 1,158 |

### Enfermería

| Id | Kind | Claim | Evidence |
| --- | --- | --- | --- |
| `read_the_ending` | trick | 1 in 3 questions asks for the incorrect option | 196 of 540 |
| `all_correct_option` | trick | "Todas son correctas" is usually the key | 81% of 58 |
| `longest_answer` | trick | The longest answer is often the key when the correct one is asked for | 48% of 130; 59% of 87 when clearly longest |
| `shortest_answer` | trick | Rule out the shortest when the correct one is asked for | 13% of 104 |
| `frequent_topics` | fact | The topics most asked about | Mentions in 540 |
| `nursing_models` | fact | Nursing models weigh little | Gordon 5, NANDA 3, Henderson 3, Orem 2 |
| `answer_letter` | myth | D is the key more often only because of "Todas son correctas" | D 22% of 454 without meta options |
| `absolute_words` | myth | "siempre", "todos" are not wrong more often | 37% of 76 |
| `hedge_words` | myth | "puede" doesn't give the key away | 21% of 62 |

The enfermería myths rest on fewer than 100 cases, below the rule above. They
stay because the interval still excludes the popular claim ("absolute words
are wrong"), but revisit them with a larger bank.

### Measured, but not a tip

| Finding | Why not |
| --- | --- |
| Enfermería: numeric middle values | 15 questions |
| Enfermería: near-identical options hold the key (76%) | 21 questions |
| Enfermería: the option repeating the prompt (41%) | 39 questions, weak |
| Enfermería: "Todas son incorrectas" is the key in "señale la incorrecta" questions | 10 of 10, too few |
| Enfermería: "Ninguna es correcta" | Too few in each polarity |
| Mercancías: questions asking for the incorrect option | 2.7%, too rare to warn about |
| Whether to guess or leave blank | The app's scoring is not checked against the real exams yet |
| Most frequent glossary terms | True, but a list of terms isn't advice. The glossary already shows them in context |

## Open decisions

- **When to show a tip.** Probably the first time the user opens the app on a
  new day. Undecided: which tip (in order, at random, the trick before its
  myth), whether every user sees every tip, and how to dismiss for good.
- **Remembering seen tips.** Tip ids become stored data then: never rename or
  reuse one (as for question codes).
- **Illustrations**, one per tip.
- **A tip about guessing**, once each bank's `ExamSpecification` scoring
  matches its real exam.
- **Screenshot journey**: add one when the page is reachable in the app.
