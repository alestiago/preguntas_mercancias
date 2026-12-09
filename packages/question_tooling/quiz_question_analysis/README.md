# quiz_question_analysis

Measures patterns in a question bank to find study tips that the data
supports: is the longest answer more often the key? Is "Todas son correctas"?
Which laws come up most? It writes a markdown report per bank edition. Only the
bank packages use it, from their analysis command (`tools/analyze_questions.dart`,
run by `tool/regen.sh`). Apps never depend on it.

## Run it

From a bank package:

```sh
fvm dart run tools/analyze_questions.dart                        # writes analysis/<edition>/report.md
fvm dart run tools/analyze_questions.dart --polarity-candidates  # lists prompts whose polarity needs reading
```

`tool/regen.sh` runs it after compiling the bank, and the verification script
fails if the committed report is out of date.

## How to read the report

Each pattern is a `Proportion`: how often it held (`hits` of `n`), its 95%
Wilson interval, and the rate chance would give (25% for "this one of four
answers is the key"). **▲/▼** means the interval excludes chance. Below 20
cases the verdict is "too few", however extreme the rate.

Most rows are split by **polarity**. A question that asks for the false
statement ("señale la INCORRECTA") wants the opposite of what a pattern of true
statements points to, so mixing both hides effects. The wording alone can't
always tell ("si **no** hay pacto…" is positive), so the polarity of every
prompt with a negation is read once, by an LLM or a person, and saved in the
bank's `analysis/<edition>/polarity.txt`. The rule for labelling is at the top
of that file. The script itself never calls an LLM: it stays deterministic.

## What it holds

| Code | Role |
| --- | --- |
| `AnalyzedQuestion`, `PolarityLabels` | A question with its polarity, meta options and answer lengths, worked out once |
| `metaOptionOf`, `polarityEvidenceOf`, `numericOptionOf`, `quantitiesIn`, `WordMarker` | Classifiers of answers and prompts |
| `Proportion`, `Verdict` | A rate against chance, with its confidence interval |
| `QuestionAnalysis` and its implementations in `src/analyses/` | One measurement each, returning a `ReportSection` |
| `renderMarkdownReport` | Renders sections as markdown |
| `loadBankAnalysisInput`, `renderBankAnalysisReport`, `runQuestionBankAnalysis` | Load a compiled bank, run every analysis, write the report |

To add an analysis, implement `QuestionAnalysis` in its own file, export it, add
it to `defaultQuestionAnalyses`, and test it with a handful of questions built
with `test/src/fixtures.dart`.

## Verify with Dart only

```sh
dart analyze
dart test --test-randomize-ordering-seed=random
```
