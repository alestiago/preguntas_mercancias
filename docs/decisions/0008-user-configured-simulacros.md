# ADR 0008: User-configured simulacros

- Status: Accepted
- Scope: simulacro setup, exam presets, saved exam results, question search
- Date: 2026-12-03

## Context

Until now a simulacro always followed the bank's first `ExamSpecification`
(ADR 0007): the same question count and rules for everyone, drawn from the
whole bank. Users want shorter or longer simulacros, and a quick simulacro of
the questions a search found.

Saved results named their exam by `examId` only, and the history looked the
rules up again in the bank. A user-made exam has no entry there, and can be
edited or deleted after a result is saved.

## Decision

- **The official exam stays fixed.** The bank's first `ExamSpecification` is
  always offered first in the setup screen, and users can't edit or delete it.
  Its id stays the `examId` of results that follow it.
- **Presets** (`ExamPreset` in `quiz_questions`: `id`, `name`,
  `questionCount`, `feedback`) are saved simulacro settings. Each bank lists
  its built-in ones in `QuestionBankManifest.defaultExamPresets`, next to its
  exams. The app copies them into the user's list the first time it reads the
  list. Users can then edit, delete or add presets. "Restaurar
  predeterminadas" puts the built-in ones back as shipped and keeps the user's
  own.
- **Preset ids are stored user data.** Built-in ids never change once
  released. Ids of presets that users create start with `custom-`. No preset id
  equals an exam id of its bank (`QuizAppConfiguration` asserts it).
- **A result stores a copy of its settings** (`ExamResultSettings`): the
  preset name (null for the official exam), the question count asked for, the
  feedback, the scoring, the draw, the term definitions, and the search text (null when drawn from
  the whole bank). The
  history shows and retakes a result from that copy, never from the current
  preset. A result counts as **official** when it has neither a preset name nor
  a search text. Only official results feed the score trend, because scores of
  exams of different length aren't comparable.
- **Simulacro from a search** draws from every question the search matches
  (`QuestionSearch.findAllCodes`), with the same draw rules as the bank. In the
  setup screen, presets and the official exam that need more questions than
  the search found are disabled, and "Todas las coincidencias" is offered.
- **Presets also choose how they score and which questions they favor**
  (2026-12-09). `PointsExamScoring` gives each correct, incorrect and
  unanswered question its points (+1, 0 and 0 by default, as the bank's exam;
  a correct answer adds more than zero and the others zero or less).
  `ExamDraw` takes any question balanced by section, the unanswered first, or
  the mistakes first, and fills up from the rest when there are too few.
  `drawExamQuestions` takes the codes of the answered questions and of the
  mistakes: which questions count as mistakes is the app's to decide, not the
  question domain's.
- **The official exam hides the definitions of terms; presets choose**
  (2026-12-12). `ExamTermDefinitions` says whether prompts link their glossary
  terms (ADR 0010) during a simulacro. An `ExamSpecification` hides them by
  default, as a real exam has no glossary, so the bank's exam and a simulacro
  of every search match (which follows its rules) show prompts as plain text.
  An `ExamPreset` keeps them by default, since presets are for studying; the
  editor has a switch only when the bank has terms. The result and the
  simulacro in progress keep the choice with their other settings, and
  practice outside a simulacro always links terms. The editor compares
  only the rules that score with the official exam's, to tag those that
  differ: every new preset keeps the definitions, and would otherwise read as
  changed.
- **A result's points come from its counts and the scoring it kept**, so no
  column stores them. They may be negative. `scoreRatio`, frozen as before,
  goes from 0 to 1: a negative score counts as 0. A simulacro passes with at
  least half of its most points, which is `scoreRatio >= 0.5`.
- **A mistake is a question whose last answer was wrong**: failed and not
  answered correctly since (`QuestionDrawHistory`). The setup reads the
  progress only for a draw that needs it, and draws as if nothing was
  answered when it fails to load.
- **Points show only when they say more than the count.** With +1, 0 and 0 a
  result reads "24/30 (80%)" as before. Otherwise the result, the history and
  a simulacro in progress with results show points ("28,25 de 40 puntos"),
  each question shows what it added or took away, and a simulacro that keeps
  its results for the end reminds what a mistake or a blank takes away.
  Points that change nothing are left out ("+0").
- **A result opens the settings it followed**, read-only and in the order of
  the editor (`ExamResultSettingsPage`), from the top bar of its summary.
- **An answer stays final.** Leaving a question blank means moving on without
  answering; a chosen answer can't be taken back, because it is recorded in
  the progress at once, like any other answer.
- **One editor.** The preset editor is the same page from settings and from
  the setup screen.
- The practice session needs no new mode: `PracticeSessionConfiguration.simulacro`
  takes the exam built from the preset, and a `ExamOrigin` (preset name
  and search text) that the result saves (ADR 0003 still holds).

## Alternatives considered

- **Built-in presets defined in `quiz_app`**: rejected. Sensible sizes depend
  on the bank (ADR 0007).
- **Results that point to a preset id**: rejected. Editing or deleting the
  preset would change or orphan old results.
- **Presets in shared preferences**: rejected. They are a list of records with
  stable ids, which fits a table, and a table shares the schema migration that
  results need anyway.
- **Built-ins kept in code with a list of user overrides**: rejected. Copying
  them on first read makes every preset the same kind of row.
- **Editable official exam**: rejected. Home and onboarding quote its numbers,
  and the trend needs one comparable exam.

## Consequences

- Schema version 3 adds `ExamPresetRecords`, `ExamPresetStates` (whether the
  built-ins were copied, and the last exam started) and the settings columns
  of `ExamResultRecords`. Results saved before it are migrated as official
  exams with feedback at the end, which is what they were.
- Schema version 5 adds the points of each kind of answer and the draw to
  `ExamPresetRecords`, `ExamResultRecords` and `ExamAttemptRecords`. Rows
  saved before get the defaults, which are how they scored and drew. The draw
  codes (`balancedBySection`, `unansweredFirst`, `mistakesFirst`) are stored
  user data.
- Schema version 6 adds the term definitions (`available` or `hidden`, stored
  user data) to the same three tables. Rows saved before get `available`,
  which is how every simulacro showed its prompts, so a simulacro in progress
  continues as it started (ADR 0009).
- Clearing progress keeps presets: they are settings, not study data.
- Tests: `exam_preset_test.dart` (quiz_questions), the migration tests in
  `quiz_database`, the tests of `exam_preset_repository` and
  `exam_repository`, `exam_setup_page_test.dart`,
  `exam_presets_page_test.dart`, `exam_preset_editor_page_test.dart`,
  `exam_result_settings_page_test.dart`, `exam_history_list_test.dart`,
  `practice_summary_page_test.dart`, `exam_settings_test.dart`,
  `practice_session_configuration_test.dart` and `simulacro_page_test.dart`
  in `quiz_app`.

## Related code

- [`exam_preset.dart`](../../packages/quiz_questions/lib/src/exams/exam_preset.dart)
- [`exam_specification.dart`](../../packages/quiz_questions/lib/src/exams/exam_specification.dart):
  `PointsExamScoring` and the draws
- [`draw_exam_questions.dart`](../../packages/quiz_questions/lib/src/exams/draw_exam_questions.dart)
- [`question_bank_manifest.dart`](../../packages/quiz_questions/lib/src/banks/question_bank_manifest.dart)
- [`quiz_database.dart`](../../packages/quiz_database/lib/src/quiz_database.dart)
- [`exam_preset_repository/`](../../packages/repositories/exam_preset_repository/)
- [`exam_result_record.dart`](../../packages/repositories/exam_repository/lib/src/exam_result_record.dart)
- [`exam_setup/`](../../packages/quiz_app/lib/src/exam_setup/)
- [`exam_presets/`](../../packages/quiz_app/lib/src/exam_presets/)
- [`exam_settings.dart`](../../packages/quiz_app/lib/src/shared/exam_settings.dart):
  rebuilding and describing a result's settings, `scoresInPoints`
- [`question_draw_history.dart`](../../packages/repositories/study_progress_repository/lib/src/question_draw_history.dart)
- [`exam_result_settings_page.dart`](../../packages/quiz_app/lib/src/history/exam_result_settings_page.dart)
- [`summary/`](../../packages/quiz_app/lib/src/practice/summary/)
- [`question_search.dart`](../../packages/quiz_search/lib/src/question/question_search.dart)
