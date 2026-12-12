# settings_repository: agent notes

- **Repository layer** (ADR 0011): no other repository among its
  dependencies, and no Flutter imports in the code. `quiz_entitlements` (pure
  Dart, not a repository) gives it `Entitlement`. It is a Flutter package
  only because shared_preferences is a Flutter plugin.
- **Keys are stored user data**: `<prefix>.answer_shuffle_enabled`,
  `<prefix>.onboarding_completed` and
  `<prefix>.developer_entitlement_override`. Renaming one loses every installed user's
  choice.
- **Keep `FakeSettingsRepository` (quiz_app_test) in step** with the contract:
  current value first, only successful writes published.

Check: `fvm exec ../../../tool/verify.sh --only settings_repository` (flutter analyze --no-pub, flutter test --no-pub).
