# settings_repository: agent notes

- **Repository layer** (ADR 0011): no other repository among its
  dependencies, and no Flutter imports in the code. It is a Flutter package
  only because shared_preferences is a Flutter plugin.
- **Keys are stored user data**: `<prefix>.answer_shuffle_enabled` and
  `<prefix>.onboarding_completed`. Renaming one loses every installed user's
  choice. `<prefix>.developer_entitlement_override` belongs to
  `entitlement_repository` now (ADR 0012): don't reuse it.
- **Keep `FakeSettingsRepository` (quiz_app_test) in step** with the contract:
  current value first, only successful writes published.

Check: `fvm exec ../../../tool/verify.sh --only settings_repository` (flutter analyze --no-pub, flutter test --no-pub).
