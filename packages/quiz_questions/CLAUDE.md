# quiz_questions: agent notes

See [README.md](README.md). Rules agents most often get wrong:

- **Pure Dart only** ([ADR 0005](../../docs/decisions/0005-question-domain-boundaries.md)).
  Never import `package:flutter`. Use `dart`, not `flutter`, to resolve, analyze
  and test this package.
- **No `dart:io`.** Parsing text sources and compiling banks live in
  [`quiz_question_compiler`](../question_tooling/quiz_question_compiler/), which apps never use.
- **Two entry points**: `quiz_questions.dart` (domain) for app and persistence
  code, and `question_ingestion.dart` (JSON codecs and their keys) only at
  trusted input boundaries and in the compiler.
- **Validation split**: JSON shape validation lives in `QuestionJsonCodec` and
  throws `FormatException`. The `Question` constructor enforces only core
  invariants and throws `ArgumentError`. Don't move one into the other.
- **Wide impact**: every other package depends on this one. `verify.sh --changed`
  re-checks all of them.

Check: `fvm exec ../../tool/verify.sh --only packages/quiz_questions`.
