# ADR 0010: Glossary terms are authored apart from the questions and linked by the compiler

- Status: Accepted
- Scope: question banks, `quiz_questions` (glossary, codec), `quiz_question_compiler`
- Date: 2026-12-07

## Context

Prompts of the SCS nursing bank are dense with clinical terms and acronyms
(EPOC, ERC, NANDA). The apps should underline a term and show its definition
on tap. The official text must stay verbatim, a bank has hundreds of
questions, and a wrong link in health content (a term underlined where it means
something else) misleads as much as a wrong definition, so every link must be
reviewable before it ships.

## Decision

- A bank's terms are authored in `assets/<edition>/glossary.txt`: id, term,
  aliases, definition and an optional source with link. `ENF.txt` and other
  official sources are never marked up.
- The compiler finds terms in the prompts, by their text and aliases, and
  writes each question's terms with their ranges into its compiled JSON
  (`promptTerms`). The apps never match text: they read `promptTerms` and
  resolve ids in `glossary.json`, which holds the terms. Since 2026-12-08 it
  also holds their aliases, for searching the glossary.
- Matching rules: whole words; acronyms exactly, other forms ignoring case but
  keeping accents; the longest form wins; only the first appearance of each
  term in a text. A form shared by two terms fails the compilation.
- Term ids are stable once released: they may be stored and sent to analytics.
- A bank without a glossary (`QuestionBankManifest.hasGlossary` false) has no
  terms, and the apps show its prompts as before (ADR 0007).

## Alternatives considered

- **Match terms in the app at runtime**: fast enough, but links would never
  show in a diff, and every app would ship the matcher.
- **Store occurrences in the glossary, keyed by question**: the glossary would
  depend on the questions, and ranges would live far from their text.
- **Mark terms in the official text**: mixes our content with the official
  list and means editing every question by hand.

## Consequences

- Changing `glossary.txt` changes the compiled questions: the diff of
  `ENF.json` shows which questions gain or lose a term, and the regen check of
  `verify.sh` fails if it was not regenerated.
- Question JSON gains an optional `promptTerms`; it is never stored, so no
  migration is needed.
- Tests: `glossary_matcher_test.dart` (rules), `question_test.dart` (ranges
  inside the prompt), the codec and parser tests, and the bank test that every
  term of a question is in the glossary.
- The app loads the glossary with the catalog (`AppDependencies.glossary`);
  if it fails to load, prompts show as plain text. Practice prompts underline
  their terms and open a sheet with the definition and source. In a
  simulacro, its `ExamTermDefinitions` decides: the official exam hides them,
  and presets show them unless the user turns them off (ADR 0008).
- Settings has a "Glosario" section, only when the bank has terms. Its page
  lists every term A–Z from the loaded glossary, and searches through
  `GlossarySearch` (`quiz_search`), indexed in the background once the
  glossary loads.
- Still to come (plans/GLOSSARY_PLAN.md): overrides for ambiguous aliases and
  wrong matches, the link report for reviewers, and terms outside practice.

## Related code

- [`glossary_matcher.dart`](../../packages/question_tooling/quiz_question_compiler/lib/src/compiler/glossary_matcher.dart)
- [`question_bank_compiler.dart`](../../packages/question_tooling/quiz_question_compiler/lib/src/compiler/question_bank_compiler.dart)
- [`glossary_text_parser.dart`](../../packages/question_tooling/quiz_question_compiler/lib/src/parsers/glossary_text_parser.dart)
- [`question.dart`](../../packages/quiz_questions/lib/src/models/question.dart)
