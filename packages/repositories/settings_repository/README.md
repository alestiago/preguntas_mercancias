# settings_repository

The device's preferences: whether answer choices are shuffled and whether
onboarding was completed. The repository layer of
[ADR 0011](../../../docs/decisions/0011-layers-and-repositories.md):
`SettingsRepository` is the contract the features use, and
`SharedPreferencesSettingsRepository` keeps it in shared preferences, its data
client.

`quiz_app` provides it to the features (`RepositoryProvider`), and
`AppDependencies` owns and closes it. Tests use `FakeSettingsRepository` from
`quiz_app_test`.

## Behavior

- Answer shuffling defaults to enabled, and onboarding to not completed.
- Keys start with the app's prefix (`<storageName>.answer_shuffle_enabled`),
  because apps that share a web origin share preferences. **The keys are
  stored user data**: never change them after a release.
- `watchAnswerShuffleEnabled` emits the current value, then each successful
  write made through the same repository. A failed write throws and keeps the
  previous value.
- The developer's entitlement override moved to `entitlement_repository`
  (ADR 0012), which reads the same key.
- Resetting question progress doesn't touch these preferences.
