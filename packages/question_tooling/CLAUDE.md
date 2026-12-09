# question_tooling: agent notes

The packages here work on question banks during development: they compile a
bank's text sources into JSON (`quiz_question_compiler`) and measure its
patterns to find study tips (`quiz_question_analysis`). Rules that hold for every
package in this folder:

- **Never shipped.** No app, no `quiz_app*` package and no runtime package may
  depend on them. Only the bank packages use them, as dev dependencies, from
  their `tools/` commands and their tests.
- **`dart:io` is fine here.** The packages read and write files on disk.
  Code that an app needs at runtime goes in `quiz_questions` instead.
- **Pure Dart** ([ADR 0005](../../docs/decisions/0005-question-domain-boundaries.md)).
  Check them with `dart`, not `flutter`.
- **Generic over banks.** Nothing here names a bank, a product or an exam. Each
  bank passes its `QuestionBankManifest` to a `run…` function from a short
  script in its own `tools/` folder.
- **The domain stays in `quiz_questions`.** Read banks through its loader and
  codecs, never by parsing JSON or text again.

A new package here follows the same layout as its siblings: add it to the
workspace in the root `pubspec.yaml` (after `quiz_questions`, before the bank
packages that use it), to the repository map in `README.md`, and to
`.github/ISSUE_TEMPLATE/task.yml`. Relative paths are one level deeper than in
`packages/`: `../../../tool/verify.sh`, `../../../analysis_options.yaml`.
