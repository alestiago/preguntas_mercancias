# ADR 0005: Question-domain package boundaries

- Status: Accepted
- Scope: question domain, ingestion, assets, and persistence APIs

## Context

Question models and the source parser are used by application state,
persistence records, the Flutter asset loader, and a command-line compiler.
Keeping them in the asset package forced pure Dart tooling and downstream
domain imports to resolve Flutter services. The same package barrel also
exposed models, parsing, and asset loading as one undifferentiated API.

## Decision

The pure Dart `quiz_questions` package owns canonical question models and the
two ingestion adapters: `QuestionJsonCodec` and `QuestionTextParser`.
`transporte_mercancias_questions_bank` owns the versioned source corpus, compilation tool,
compiled Flutter assets, and `QuestionBankLoader`.

Consumers import the narrowest entry point:

- domain/application/persistence code uses
  `package:quiz_questions/quiz_questions.dart`;
- trusted ingestion and compiler code uses
  `package:quiz_questions/question_ingestion.dart`;
- Flutter composition that loads bundled assets uses
  `package:transporte_mercancias_questions_bank/transporte_mercancias_questions_bank.dart`.

JSON schema validation stays in the ingestion codec. Direct `Question`
construction enforces only the invariants every in-memory consumer requires.
Practice-session results remain app-owned as `PracticeSummary`; they are not
part of the reusable question catalog.

The repositories (`packages/repositories/`, ADR 0011) expose their contracts,
implementations and models, but not the generated Drift database API, which
stays in `quiz_database`.

Package names state ownership (renamed 2026-12-01; formerly `pm_questions` and
`pm_persistence`): `quiz_*` packages are shared between apps, while `pm_*` and
`scs_*` packages belong to one product. Shared packages never depend on a
product's package, and one product never depends on another's. Repository
packages, named `<domain>_repository` (ADR 0011), are shared too.
`tool/verify.sh` enforces this for `packages/` and `apps/`.

Updated 2026-12-08: question banks live in `packages/questions_bank/` and are
named after their exam, not their app (`transporte_mercancias_questions_bank`,
formerly `pm_questions_bank`; `scs_enfermero_questions_bank`). They still
belong to one product: `pm_product_of` in `tool/packages.sh` maps each bank
that lacks a product prefix to its product, so the check above still applies.

Updated 2026-12-01 (ADR 0007): `quiz_questions` also owns exam rules, the bank
manifest, and a loader that takes a `loadString` function, so it stays pure Dart.
Compilation needs `dart:io` and has its own entry point,
`package:quiz_questions/question_compiler.dart`. Bank packages hold only content
and a manifest, and need no Flutter dependency.

Updated 2026-12-07: parsing text sources and compiling banks moved from
`quiz_questions` to `quiz_question_compiler` (`QuestionTextParser`,
`GlossaryTextParser`, `GlossaryMatcher`, `compileQuestionBank`,
`loadCompiledQuestionBank`). Only the bank packages use it, as a dev
dependency, so `dart:io` code is out of every app's dependency graph instead of
behind an entry point. `quiz_questions` keeps the domain, the JSON codecs and
the loader; `question_compiler.dart` is gone.

## Consequences

- The question domain and its tests run with Dart alone.
- Flutter asset services cannot leak through a domain import.
- Persistence depends on canonical option identity without depending on the
  Flutter question-bank package.
- New serialization formats belong at an ingestion boundary rather than as
  constructors on domain entities.
- A future non-Flutter catalog adapter can depend on `quiz_questions` without a
  second domain-package split.

## Related code

- [`packages/quiz_questions/lib/quiz_questions.dart`](../../packages/quiz_questions/lib/quiz_questions.dart)
- [`packages/quiz_questions/lib/question_ingestion.dart`](../../packages/quiz_questions/lib/question_ingestion.dart)
- [`packages/question_tooling/quiz_question_compiler/lib/quiz_question_compiler.dart`](../../packages/question_tooling/quiz_question_compiler/lib/quiz_question_compiler.dart)
- [`packages/questions_bank/transporte_mercancias_questions_bank/lib/transporte_mercancias_questions_bank.dart`](../../packages/questions_bank/transporte_mercancias_questions_bank/lib/transporte_mercancias_questions_bank.dart)
- [`packages/quiz_database/lib/quiz_database.dart`](../../packages/quiz_database/lib/quiz_database.dart) and the repositories in [`packages/repositories/`](../../packages/repositories/) (ADR 0011)
