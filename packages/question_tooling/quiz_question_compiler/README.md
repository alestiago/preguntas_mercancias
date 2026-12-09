# quiz_question_compiler

Turns a question bank's text sources into the JSON that apps load. Only the
bank packages use it, from their compile command
(`tools/compile_question_assets.dart`, run by `tool/regen.sh`) and their tests.
Apps never depend on it: they read the compiled JSON with the loader in
[`quiz_questions`](../../quiz_questions/).

## What it holds

| Code | Role |
| --- | --- |
| `QuestionTextParser` | Reads the questions of a section's `.txt`, through `QuestionJsonCodec` |
| `GlossaryTextParser` | Reads `glossary.txt`: terms and their aliases (ADR 0010) |
| `readLabeledRecords` (not exported), `readContentLines` | The one-field-per-line format both parsers read, with `#` comments; and the plain line lists such as `non_shuffleable.txt`, which `quiz_question_analysis` reads too |
| `GlossaryMatcher` | Finds glossary terms in a prompt (ADR 0010) |
| `compileQuestionBank`, `runQuestionBankCompiler` | Writes a bank's compiled JSON |
| `loadCompiledQuestionBank`, `loadCompiledGlossary` | Load the compiled JSON from disk, as an app would from its assets, for tests |

The library re-exports the domain API of `quiz_questions`, so a bank's tool or
test needs only this import.

## Verify with Dart only

```sh
dart analyze
dart test --test-randomize-ordering-seed=random
```
