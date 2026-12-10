# exam_preset_repository

The simulacro presets of one bank, and the last exam or preset started
([ADR 0008](../../../docs/decisions/0008-user-configured-simulacros.md)). The
repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md):
`ExamPresetRepository` is the contract the features use, and
`DriftExamPresetRepository` keeps it in the quiz database
([`quiz_database`](../../quiz_database/)), its data client.

## Behavior

- A repository is created with the bank's default presets. The first read
  copies them into the user's list, so they can be edited and deleted like the
  user's own. "Restaurar predeterminadas" puts them back as shipped and keeps
  the user's own.
- `watchPresets` emits the list on subscription, then every change, also
  changes made through another repository on the same database.
- Clearing question progress keeps presets: they are settings, not study data.
- Preset ids are stored user data: built-in ids never change after a release,
  and the user's start with `custom-`.

## Ownership

The repository doesn't own the database. `quiz_app`'s `AppDependencies` opens
it, gives it to every store and repository of the user's data, and closes it
after them. Tests use `FakeExamPresetRepository` from `quiz_app_test`.
