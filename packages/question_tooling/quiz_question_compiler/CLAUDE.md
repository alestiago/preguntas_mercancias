# quiz_question_compiler: agent notes

See [README.md](README.md) and the rules for every package here in
[../CLAUDE.md](../CLAUDE.md). Rules agents most often get wrong:

- **Never a dependency of an app or a feature package.** It uses `dart:io` and
  exists only for the bank packages' compile command and tests, which take it
  as a dev dependency.
- **Pure Dart** ([ADR 0005](../../../docs/decisions/0005-question-domain-boundaries.md)).
  Use `dart`, not `flutter`, to analyze and test it.
- **The domain stays in `quiz_questions`**: models, JSON codecs and the loader.
  This package reads sources and writes JSON; the format of that JSON is the
  codecs' (`QuestionJsonKeys`), so a new field starts in `quiz_questions`.
- **Text sources are parsed through the codec**, so they get the same
  validation as the compiled JSON. Don't build `Question`s directly here.
- **The matcher is the only place that links terms to questions** (ADR 0010).
  The apps never match text.

Check: `fvm exec ../../../tool/verify.sh --only quiz_question_compiler`.
