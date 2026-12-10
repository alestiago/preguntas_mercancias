# study_progress_repository

Every answer of one bank and the lifetime progress they add up to
([ADR 0002](../../../docs/decisions/0002-ever-correct-progress.md)), and which
questions count as answered or as mistakes still to fix
([ADR 0008](../../../docs/decisions/0008-user-configured-simulacros.md)). The
repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md):
`StudyProgressRepository` is the contract the features use, and
`DriftStudyProgressRepository` keeps it in the quiz database
([`quiz_database`](../../quiz_database/)), its data client.

## Behavior

- `recordAnswer` appends the answer and updates its question's progress in
  one transaction. Called inside another write's transaction on the same
  database, such as saving the simulacro in progress, it joins it.
- `watchSnapshot` and `watchAnswerHistory` emit the current value, then every
  change, also changes made through another repository on the same database.
  History is newest first and bounded by the caller's limit.
- `clear` deletes the bank's answers and progress. Simulacros are kept apart:
  «Reiniciar progreso» clears them too, in their own place.
- `QuestionDrawHistory` tells the answered questions and the mistakes (last
  answer wrong), and `drawCountsIn` how many of a catalog each draw favors.

## Ownership

The repository doesn't own the database. `quiz_app`'s `AppDependencies`
opens it, gives it to every store and repository of the user's data, and
closes it after them. Tests use `FakeStudyProgressRepository` from
`quiz_app_test`.
