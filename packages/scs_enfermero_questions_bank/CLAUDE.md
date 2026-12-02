# scs_enfermero_questions_bank: agent notes

See [README.md](README.md) for the source, format and known quirks. Rules:

- **The official PDF wins.** Text and answers are verbatim, typos included. Never
  change an answer because it looks wrong. Cite an official correction in the commit.
- **Codes are user data** once an app ships. Never rename or reuse one. A new
  SCS list is a new edition folder and a new code prefix.
- **Positional options**: if an option refers to the others, add its question to
  `non_shuffleable.txt`.
- **Never edit the JSON**: run `fvm dart run tools/compile_question_assets.dart`.
- **Pure Dart**: only content, manifest and compiler command. Parsing, loading and
  compiling live in `quiz_questions`.

Check: `fvm exec ../../tool/verify.sh --only packages/scs_enfermero_questions_bank`.
