# quiz_question_analysis: agent notes

See [README.md](README.md) and the rules for every package here in
[../CLAUDE.md](../CLAUDE.md). Rules agents most often get wrong:

- **Never call an LLM from the code.** Judgements an LLM makes (polarity) are
  saved in a bank's `analysis/<edition>/polarity.txt` and read from there, so
  the report is the same on every run. After a bank changes, list the new
  candidates with `--polarity-candidates` and label them by the rule at the top
  of that file.
- **Never edit a report.** `analysis/<edition>/report.md` is generated; a hook
  blocks hand edits. Change the analysis or the labels and run `tool/regen.sh`.
- **Compare with chance, split by polarity.** A new rate is a `Proportion` with
  the right `chance` (0.25 for one answer of four, 0.5 for a pair), and goes
  through `rowsByPolarity` when the pattern is about true statements.
- **A report is evidence, not a tip.** Showing a tip in an app is a product
  decision for the app's configuration (ADR 0007), made from the report.
- **No bank names.** Analyses work on any `QuestionBankManifest`.

Check: `fvm exec ../../../tool/verify.sh --only quiz_question_analysis`.
