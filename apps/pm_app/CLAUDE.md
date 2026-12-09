# pm_app: agent notes

A thin shell over [`quiz_app`](../../packages/quiz_app/CLAUDE.md). Rules:

- **No features here.** If another product could want it, it goes in `quiz_app`
  or `ui_kit`. This package has configuration, brand, art and runners.
- **Assets go through `Assets`** (`lib/gen/assets.gen.dart`, flutter_gen), never
  a path string. After adding or renaming a file in `assets/`, run
  `fvm exec ../../tool/regen.sh pm_app` and commit the generated file with it.
- **Strings go in `lib/l10n/app_es.arb`** (`PmLocalizations`), not in Dart: the
  configuration reads them as `Localized` values. Run
  `fvm exec ../../tool/regen.sh pm_app` after editing it and commit the
  generated `app_localizations*.dart` with it. Text that needs formatting is
  markdown (`**bold**`).
- **`storageName` is user data** after a release: changing it loses progress.
- **Onboarding copy** must match how the app behaves.
- **Widgetbook**: a widget exported from `lib/component_library.dart` needs a use
  case in `../../widgetbook/src/pm_app/lib/src/...` at the mirrored path.

Check: `fvm exec ../../tool/verify.sh --only pm_app --only widgetbook`.
