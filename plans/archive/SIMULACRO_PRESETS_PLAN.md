---
status: done
updated: 2026-12-09
issue: none yet (implemented in one change, S01–S08)
---

# Plan: simulacro presets and simulacros from a search

Users want to choose how long a simulacro is and when they see whether they
were right, and to make a quick simulacro of the questions a search found.
The rules are in [ADR 0008](../../docs/decisions/0008-user-configured-simulacros.md).

## 1. UX

- **Setup screen.** The Simulacro button on home and in the history opens
  "Nuevo simulacro": a list of radio options with the official exam first
  (locked), then the user's presets, each with its question count and
  feedback. The last one started is selected. "Nueva plantilla" opens the
  editor and comes back with the new preset selected. "Empezar" starts it.
- **From a search.** With results on screen, the search offers "Simulacro con
  estos resultados". The setup screen then says how many questions matched,
  disables the options that need more, and adds "Todas las coincidencias (N)".
- **Settings.** "Plantillas de simulacro" lists the presets. Tapping one opens
  the editor (name, number of questions, feedback, delete). The app bar offers
  "Nueva plantilla" and "Restaurar predeterminadas".
- **History.** Each result says what it was ("Examen oficial", the preset
  name, and the search text). The trend uses official results only.

## 2. Items

| ID | What | Package |
| --- | --- | --- |
| S01 | `ExamPreset`, `QuestionBankManifest.defaultExamPresets`, built-ins of each bank | `quiz_questions`, banks |
| S02 | `ExamResultSettings` saved with each result; history reads it | `quiz_persistence`, `quiz_app` |
| S03 | `ExamPresetStore` (Drift), built-ins copied on first read, restore defaults, last used | `quiz_persistence` |
| S04 | Presets list and editor in settings | `quiz_app/exam_presets` |
| S05 | Setup screen from home and history | `quiz_app/simulacro_setup` |
| S06 | `QuestionSearch.findAllCodes` | `quiz_search`, fake |
| S07 | "Simulacro con estos resultados" | `quiz_app/search` |
| S08 | Result page and list show the settings; trend official only | `quiz_app/history` |

S02 and S03 share schema version 3 and one migration.

## 3. Built-in presets

Both banks ship the same three for now: "Repaso rápido" (10 questions, answers
shown at once), "Simulacro largo" (60) and "Maratón" (120). Their ids
(`quick`, `long`, `marathon`) are stored data.

## 4. Out of scope

- Time limits (`ExamTimeLimit` has one variant, and ending an exam on time
  needs work in `PracticeBloc`).
- Choosing sections in a preset.
- Grouping the trend by preset.
