# exam_repository

The simulacros of one bank: the one in progress
([ADR 0009](../../../docs/decisions/0009-paused-simulacros.md)) and the saved
results with a copy of their settings
([ADR 0008](../../../docs/decisions/0008-user-configured-simulacros.md)). The
repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md):
`ExamRepository` is the contract the features use, and `DriftExamRepository`
keeps it in the quiz database ([`quiz_database`](../../quiz_database/)), its
data client.

## Behavior

- A bank has one simulacro in progress at most: saving one replaces any other.
- `recordExamAnswer(attempt, recordAnswer: …)` saves the attempt and runs the
  answer's write, `StudyProgressRepository.recordAnswer` in the app, in one
  transaction: both or neither.
- `recordExamResult` saves a result and its questions in one transaction,
  rejects questions that don't add up to its counts, and deletes the attempt
  with its id. A result's points come from its counts and the scoring it kept.
- Results are listed newest finished first, bounded; their questions load
  apart, in the order they were asked. `loadExamResultsByIds` finds the
  results that answers' `examSessionId`s belong to.
- `clear` deletes the results and the attempt. «Reiniciar progreso» also
  clears the answers, in `StudyProgressRepository`.

## Ownership

The repository doesn't own the database. `quiz_app`'s `AppDependencies`
opens it, gives it to every repository of the user's data, and closes it
after them. Tests use `FakeExamRepository` from `quiz_app_test`.
