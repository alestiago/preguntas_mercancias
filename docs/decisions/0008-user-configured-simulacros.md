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
  feedback, and the search text (null when drawn from the whole bank). The
  history shows and retakes a result from that copy, never from the current
  preset. A result counts as **official** when it has neither a preset name nor
  a search text. Only official results feed the score trend, because scores of
  exams of different length aren't comparable.
- **Simulacro from a search** draws from every question the search matches
  (`QuestionSearch.findAllCodes`), with the same draw rules as the bank. In the
  setup screen, presets and the official exam that need more questions than
  the search found are disabled, and "Todas las coincidencias" is offered.
- **One editor.** The preset editor is the same page from settings and from
  the setup screen.
- The practice session needs no new mode: `PracticeSessionConfig.simulacro`
  takes the exam built from the preset, and a `SimulacroOrigin` (preset name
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
- Clearing progress keeps presets: they are settings, not study data.
- Tests: `exam_preset_test.dart` (quiz_questions), the store and migration
  tests in `quiz_persistence`, `simulacro_setup_page_test.dart`,
  `exam_presets_page_test.dart` and `exam_history_list_test.dart` in
  `quiz_app`.

## Related code

- [`exam_preset.dart`](../../packages/quiz_questions/lib/src/exams/exam_preset.dart)
- [`question_bank_manifest.dart`](../../packages/quiz_questions/lib/src/banks/question_bank_manifest.dart)
- [`quiz_database.dart`](../../packages/quiz_persistence/lib/src/database/quiz_database.dart)
- [`exam_preset_store.dart`](../../packages/quiz_persistence/lib/src/stores/exam_preset_store.dart)
- [`exam_result_record.dart`](../../packages/quiz_persistence/lib/src/models/exam_result_record.dart)
- [`simulacro_setup/`](../../packages/quiz_app/lib/src/simulacro_setup/)
- [`exam_presets/`](../../packages/quiz_app/lib/src/exam_presets/)
- [`question_search.dart`](../../packages/quiz_search/lib/src/question_search.dart)
