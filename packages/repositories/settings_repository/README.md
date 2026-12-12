# settings_repository

The device's preferences: whether answer choices are shuffled, whether
onboarding was completed, and the entitlements a developer tests the app
with. The repository layer of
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
- The entitlement override (`<storageName>.developer_entitlement_override`)
  is a list of `Entitlement.id`s, absent when the real entitlements apply.
  An empty list owns nothing. Ids a build doesn't know are left out. It is a
  developer option: `quiz_app`'s `EntitlementsCubit` honors it only in debug
  builds.
- Resetting question progress doesn't touch these preferences.
