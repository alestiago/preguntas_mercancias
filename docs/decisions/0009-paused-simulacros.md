# ADR 0009: Paused simulacros

- Status: Accepted
- Scope: simulacro attempts, leaving a simulacro, saved exam data
- Date: 2026-12-03

## Context

Leaving a simulacro used to lose it ("Perderás el progreso de este intento").
Its answers were already saved one by one, with their `examSessionId`, and
counted for progress (ADR 0002), but the attempt itself was not: which
questions it drew, in which order, the order of their answers, where the user
was and how long it took. Users want to stop a long simulacro and finish it
later.

## Decision

- **A simulacro in progress is saved as it goes.** From its first answer, each
  answer saves the whole attempt (`ExamAttemptRecord`) in the same transaction
  as the answer itself. Leaving, and the app going to the background, also
  save where the user was and the time, even before the first answer.
- **Leaving always asks what to do**, even before the first answer: "Pausar y
  salir" (the main action), "Descartar intento" or "Cancelar". Pausing a
  simulacro without answers keeps it too: the user said so. Discarding deletes
  the attempt; its answers keep counting for progress, as abandoned
  simulacros' always did.
- **One simulacro in progress per bank.** Saving an attempt replaces any other
  of its bank. Before starting another simulacro (the setup screen or "Repetir
  simulacro"), the app asks whether to discard the one in progress.
- **Continuing restores the attempt exactly**: the same questions in the same
  order, each with its answers in the same order, the answered ones locked,
  the current question, and the time. The time spent paused doesn't count.
  The attempt keeps its `examSessionId` and start time, so its old and new
  answers and its result belong to one simulacro.
- **Finishing is atomic.** `recordExamResult` saves the result and deletes the
  attempt with the same id in one transaction, so a simulacro is never both
  finished and in progress.
- **Attempts don't expire.** They go when finished, discarded, replaced, or
  when progress is reset.
- **Questions that left the bank** (after an app update) are dropped from the
  attempt when it continues. An attempt with none left is discarded.
- **Where users see it**: a "Simulacro sin terminar" card on home, at the top
  of the setup screen, and in an "En curso" section of the history's
  simulacros tab, each with "Continuar" and "Descartar".
- The session mode stays `simulacro` (ADR 0003). A resumed launch carries the
  saved attempt; nothing else changes how the session ends.

## Alternatives considered

- **An explicit "Pausar" button that saves on demand**: rejected. A dead
  battery or a killed app would lose the attempt, and users would have to
  remember to press it.
- **Several simulacros in progress**: rejected for now. One card and one
  "Continuar" are clearer, and it is what users almost always want.
- **Attempts in their own store**: rejected. Finishing must save the result
  and delete the attempt in one transaction, and resetting progress must
  delete attempts, so they belong with the results (`ExamRepository` since
  ADR 0011). Answers live in `StudyProgressRepository`; an attempt and its
  answer still save in one transaction, which `ExamRepository` opens.
- **Saving only the changes of each answer**: rejected for now. Saving the
  whole attempt is simpler and cheap at simulacro sizes.

## Consequences

- Schema version 4 adds `ExamAttemptRecords` and `ExamAttemptQuestionRecords`.
- `QuestionAnswerPresentation.inSavedOrder` rebuilds the shown order of a
  question's answers.
- `StopwatchPracticeSessionClock` starts from the time an attempt already had.
- Tests: the migration tests in `quiz_database`, the tests of
  `exam_repository` (including an answer that rolls back with its attempt),
  `pending_exam_attempt_cubit_test.dart`, the resume and
  exit tests of `PracticeBloc`, and `paused_simulacro_test.dart` (pause, close
  the app, continue, finish).

## Related code

- [`quiz_database.dart`](../../packages/quiz_database/lib/src/quiz_database.dart)
- [`exam_attempt_record.dart`](../../packages/repositories/exam_repository/lib/src/exam_attempt_record.dart)
- [`exam_repository.dart`](../../packages/repositories/exam_repository/lib/src/exam_repository.dart)
- [`pending_exam_attempt_cubit.dart`](../../packages/quiz_app/lib/src/exam_attempts/cubit/pending_exam_attempt_cubit.dart)
- [`practice_bloc.dart`](../../packages/quiz_app/lib/src/practice/bloc/practice_bloc.dart)
- [`exam_attempts/`](../../packages/quiz_app/lib/src/exam_attempts/)
