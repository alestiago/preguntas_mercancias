# ADR 0007: One app, many products

- Status: Accepted
- Scope: app composition, question banks, exam rules and stored data
- Date: 2026-12-01

## Context

A second product (SCS nursing questions) will reuse the mercancías app with
another bank, brand and exam.

## Decision

- `packages/quiz_app` holds every feature. A product in `apps/` is a thin shell
  that passes a `QuizAppConfiguration` to `runQuizApp`.
- Features read the configuration. They never ask which product is running.
- A bank is a `QuestionBankManifest` value in its own pure Dart package. Loading,
  parsing and compiling are shared in `quiz_questions`.
- A question may have no `reference`. A bank without topics has one section, and
  the section selector is hidden.
- An exam is an `ExamSpecification`. Draw, time limit, scoring and feedback are
  sealed types with only the variants that work, so no bank can ask for a rule
  that would be ignored. Home offers the first exam of the bank. (Since
  2026-12-03 through the simulacro setup, which offers it first and locked,
  next to the user's presets: see ADR 0008.)
- By default an exam keeps the results for its summary (`EndOfExamFeedback`), as
  a real exam does: no colors, score or right answer while it runs, for sight or
  for screen readers. `ImmediateExamFeedback` shows them after each answer, as
  practice does. Answers stay locked once chosen, because the attempt is saved
  then. (Added 2026-12-02.)
- Every stored answer has a bank ID, and a store reads, writes and clears one
  bank. Each product names its own database and prefixes its preferences.

No product had been released, so the database, the preference keys, the JSON key
(`norma`, now `reference`) and the application ID changed without a migration.
Schema version 1 is the new baseline. ADR 0004 applies from the first release.

## Alternatives considered

- **Android flavors of one app**: every brand's content would meet in one package,
  and web has no flavors to match.
- **Separate repositories**: versioning cost, with one developer.
- **Optional fields such as `Duration? timeLimit` before they work**: a bank could
  set a value that the app ignores.

## Consequences

- A new product is a bank, a configuration and platform folders.
- Several banks in one product need UI work, but no migration.
- Enforced by the boundary check in `tool/verify.sh`, and by
  `packages/quiz_app/test/src/app/quiz_app_test.dart`, which runs the app on a
  bank unlike mercancías.

## Related code

- [`packages/quiz_app/lib/src/app/quiz_app_configuration.dart`](../../packages/quiz_app/lib/src/app/quiz_app_configuration.dart)
- [`packages/quiz_questions/lib/src/exams/exam_specification.dart`](../../packages/quiz_questions/lib/src/exams/exam_specification.dart)
- [`packages/quiz_questions/lib/src/banks/question_bank_manifest.dart`](../../packages/quiz_questions/lib/src/banks/question_bank_manifest.dart)
- [`apps/pm_app/lib/src/pm_configuration.dart`](../../apps/pm_app/lib/src/pm_configuration.dart)
