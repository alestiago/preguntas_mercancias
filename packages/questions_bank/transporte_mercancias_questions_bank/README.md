# transporte_mercancias_questions_bank

The versioned mercancías questions, their compiled assets, and `transporteMercanciasQuestionBank`,
the manifest that describes them. Pure Dart: the loader is shared in
[`quiz_questions`](../../quiz_questions/), and the parser and compiler in
[`quiz_question_compiler`](../../quiz_question_compiler/).

## Current edition and source ownership

`pm_260326` is the current bank-edition identifier. Treat the label as an
opaque corpus version; changing editions is a deliberate data update.

| Path | Role |
| --- | --- |
| `assets/pm_260326/pm1A.txt` … `pm1H.txt` | Canonical editable source for sections 1A–1H |
| `assets/pm_260326/non_shuffleable.txt` | Canonical positional-answer overrides |
| `assets/pm_260326_json/*.json` | Generated, checked-in runtime assets |
| `tools/compile_question_assets.dart` | Deterministic source-to-JSON compiler |
| `upstream/pm_260326/` | Archival copy of the upstream text files. Nothing reads it |

Make corrections in `assets/pm_260326/`, regenerate, and review the JSON diff.
Only update `upstream/` when intentionally replacing the archived upstream
copy.

## Source format

Each text record begins with `COD:` and uses `PREGUNTA:`, answer labels
`A:` through `D:`, `SOLUCION:`, `NORMA:`, and optional
`REFERENCIA DOCTRINAL:` fields. Unlabelled non-empty lines continue the
preceding field.

Some answer text refers to positions such as “todas las anteriores.” Put one
question code per line in `non_shuffleable.txt` to preserve its source order.
Blank lines and lines beginning with `#` are ignored. Compilation warns when
an override code matches no source question; investigate that warning before
committing generated output.

Parsing and JSON schema validation are implemented by `quiz_questions`, keeping
this package focused on content.

## Compile assets

From this package directory:

```sh
fvm dart run tools/compile_question_assets.dart
```

The command compiles all eight sections into `assets/pm_260326_json`. Do not
edit generated JSON by hand. The root verification command regenerates these
files and fails on drift.

When adding a section, update the source files, the manifest
in `lib/transporte_mercancias_questions_bank.dart`, and tests together.

## Test and analyze

```sh
fvm dart analyze
fvm dart test --test-randomize-ordering-seed=random
```

Run `fvm exec ./tool/verify.sh` from the repository root before submitting a
change.
