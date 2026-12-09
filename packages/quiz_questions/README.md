# quiz_questions

Pure Dart question domain and JSON codecs shared by the Flutter app,
persistence adapters, the asset loader, and the compiler in
[`quiz_question_compiler`](../question_tooling/quiz_question_compiler/).

This package intentionally has no Flutter dependency.

## Entry points

| Import | API |
| --- | --- |
| `package:quiz_questions/quiz_questions.dart` | Questions, glossary, catalog, exam rules, bank manifest and loader |
| `package:quiz_questions/question_ingestion.dart` | JSON codecs and their keys, plus the domain API |

Use the domain entry point in application and persistence code. Import the
ingestion entry point only at a trusted input boundary or in the compiler.
Parsing text sources and compiling banks (`dart:io`) live in
`quiz_question_compiler`.

## Validation boundary

`QuestionJsonCodec.decode` performs schema validation and reports malformed
external data as `FormatException`. `QuestionTextParser`, in
`quiz_question_compiler`, maps source records through that same codec.

Direct `Question` construction enforces the smaller set of invariants required
by every in-memory question: non-blank fields, four unique A–D answers,
non-blank answer text, and a correct option present in the answers. Invalid
direct construction throws `ArgumentError`.

This keeps elaborate JSON-shape validation at ingestion without allowing
malformed direct instances to fail later during answer lookup or presentation.

## Verify with Dart only

```sh
dart pub get --enforce-lockfile
dart analyze
dart test --test-randomize-ordering-seed=random
```

The repository-level verification script runs these commands independently of
Flutter package analysis and tests.
