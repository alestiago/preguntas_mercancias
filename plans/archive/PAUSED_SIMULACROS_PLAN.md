---
status: done
updated: 2026-12-09
issue: none yet (implemented in one change, P01–P07)
---

# Plan: pause a simulacro and continue it later

Users want to stop a simulacro and finish it later. The rules are in
[ADR 0009](../../docs/decisions/0009-paused-simulacros.md). The product owner
chose, on 2026-12-03: one simulacro in progress at a time, paused time doesn't
count, and attempts don't expire.

## 1. UX

- **Leaving.** With at least one answer, the close button and the system back
  ask "¿Qué quieres hacer con el simulacro?": "Pausar y salir", "Descartar
  intento" or "Cancelar". Without answers, it leaves at once and saves
  nothing.
- **Saved as it goes.** Every answer saves the attempt, and so does the app
  going to the background, so a killed app loses nothing.
- **Continuing.** The same questions, answer order and answers, at the
  question where the user left, with the timer from where it stopped.
- **Where it shows.** A "Simulacro sin terminar" card with the preset (or
  "Examen oficial") and the search, "12 de 30 respondidas · 08:41",
  "Continuar" and "Descartar":
  - on home, above everything;
  - at the top of "Nuevo simulacro";
  - in the history's simulacros tab, under "En curso".
- **Starting another.** The setup screen and "Repetir simulacro" ask "¿Descartar
  el simulacro sin terminar?" first.

## 2. Items

| ID | What | Package |
| --- | --- | --- |
| P01 | `ExamAttemptRecord`; schema v4 with migration | `quiz_persistence` |
| P02 | Store: save with each answer, load, watch, discard; finishing deletes the attempt; clear deletes it | `quiz_persistence`, fake |
| P03 | Answer order from a saved attempt; clock with a starting time | `quiz_app/practice` |
| P04 | `PracticeBloc` saves the attempt, resumes it, pauses and discards | `quiz_app/practice` |
| P05 | Exit dialog with pause, discard and cancel; save on going to the background | `quiz_app/practice` |
| P06 | Pending card on home, setup and history; continue and discard | `quiz_app/exam_attempts` |
| P07 | Ask before replacing the attempt (setup, retake) | `quiz_app` |

## 3. Out of scope

- Several simulacros in progress.
- Syncing an attempt between devices.
