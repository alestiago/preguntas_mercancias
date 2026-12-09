# scs_preguntas: agent notes

A thin shell over [`quiz_app`](../../packages/quiz_app/CLAUDE.md) for the SCS
nursing bank. Rules:

- **No features here.** If another product could want it, it goes in `quiz_app`
  or `ui_kit`. This package has configuration, brand and runners.
- **Assets go through `Assets`** (`lib/gen/assets.gen.dart`, flutter_gen), never
  a path string. After adding or renaming a file in `assets/`, run
  `fvm exec ../../tool/regen.sh scs_preguntas` and commit the generated file with it.
- **Strings go in `lib/l10n/app_es.arb`** (`ScsLocalizations`), not in Dart: the
  configuration reads them as `Localized` values. Run
  `fvm exec ../../tool/regen.sh scs_preguntas` after editing it and commit the
  generated `app_localizations*.dart` with it. Text that needs formatting is
  markdown (`**bold**`).
- **`storageName` is user data** after a release: changing it loses progress.
- **Not official.** Don't use the logo or colors of the Servicio Canario de la
  Salud, and keep `questionCredits`: the SCS allows reuse only if the source is
  cited (see the [bank README](../../packages/questions_bank/scs_enfermero_questions_bank/README.md)).
- **Onboarding copy** must match how the app behaves. The tests check the
  numbers it states (500+ questions, the exam length).
- **Widgetbook**: a widget exported from `lib/component_library.dart` needs a use
  case in `../../widgetbook/src/scs_preguntas/lib/src/...` at the mirrored path.

Check: `fvm exec ../../tool/verify.sh --only scs_preguntas --only widgetbook`.
