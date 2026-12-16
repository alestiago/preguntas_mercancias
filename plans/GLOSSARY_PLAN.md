---
status: active
updated: 2026-12-07
issue: none yet (G01–G06 in part, see §5)
---

# Plan: glossary terms in question prompts

Prepared on 2026-12-06. Words and phrases of a question prompt that have a
definition show a dotted underline; tapping one opens a sheet with its
definition and source. SCS nursing goes first, because its questions are
dense with clinical terms and acronyms. The code is shared, so PM gets it the
day it writes a glossary.

This is the first step of [SCS_EXPLANATIONS_PLAN.md](SCS_EXPLANATIONS_PLAN.md):
definitions of terms are cheaper to write and review than explanations of
answers, and they help in every question where a term appears.

## 1. Goals and non-goals

Goals:

- A user who doesn't know a term in a prompt can read what it means without
  leaving the question.
- Every link between a question and a term can be reviewed in a diff before it
  ships. A wrong link in health content is worse than none.
- The official text (`ENF.txt`) stays verbatim.
- A bank without a glossary looks exactly as today (ADR 0007).

Non-goals:

- Terms in answers. The format leaves room for them (§4.2), but they come later.
- Searching or filtering by term. The data allows it later (§4.5).
- Writing every definition. The pilot (G07) covers the most frequent terms.

## 2. Where we are

- `AppAnnotatedText` and `AppTextAnnotation` in `ui_kit` (with the dotted
  underline, the selected highlight and the compositional
  `AppTextDecoration` API) are done, with tests and a Widgetbook story.
- The look was approved in a design mock (private artifact,
  https://claude.ai/artifact/AZhdEE1Xg7MYazGeEo8331): dotted underline in the
  accent color; the selected term keeps a soft highlight while its sheet shows
  the term, the definition and a secondary source line.
- `compileQuestionBank` turns `ENF.txt` into `ENF.json`, and already merges a
  per-question side file into the questions: `non_shuffleable.txt` becomes
  `"shuffleable": false`. This plan follows that pattern.
- `PracticeQuestionPanel` shows the prompt with a plain `Text`.
- Question JSON is only read from bundled assets (compiler, parser, loader); it
  is never stored. Adding a field needs no migration.
- Nothing in the repo opens external links: there is no `url_launcher`.
- Adding `promptTerms` doesn't rebuild the search index: its fingerprint covers
  only the rows that `quiz_search` derives from the search fields.

## 3. Decisions taken

Discussed with the product owner on 2026-12-06.

| ID | Decision | Why |
| --- | --- | --- |
| D1 | Terms are found automatically by the compiler, from each term's text and aliases. Per-question exceptions go in a side file. | Linking 540 questions by hand doesn't scale. |
| D2 | Each question stores its terms (`promptTerms`, with ranges) in the generated JSON. The glossary knows nothing about questions. | The diff of `ENF.json` shows which questions gain or lose a link. The ranges sit next to the text they index and are generated with it, so they can't drift. The app does no matching. |
| D3 | Aliases are authored in `glossary.txt`. Revised 2026-12-08: they are generated into `glossary.json` too, because glossary search (G09) finds terms by them. | They are the input of matching; the id is its output. The app only resolves ids. The bank writes one concept in several ways ("úlcera por presión", "úlceras por presión", "UPP"). |
| D4 | An alias may belong to several terms; each question where it appears must then say which one applies. | "ERC" is the European Resuscitation Council in ENF23-142, 144 and 150, and chronic kidney disease ("enfermedad renal crónica") in ENF23-177. Guessing would be wrong in one of them. |
| D5 | Terms may cite a source, by name (`FUENTE`) and link (`FUENTE_URL`). | Readers who want to go deeper can, and reviewers can check the definition. The app stays offline: the definition must be enough by itself. |
| D6 | Only the first appearance of each term in a text is linked. | Underlining every repetition is noise. |

Rejected alternatives are in §9.

## 4. Design

### 4.1 Authored files

```text
packages/questions_bank/scs_enfermero_questions_bank/assets/
  enfermero_231130/
    ENF.txt                  # official, unchanged
    non_shuffleable.txt
    glossary.txt             # new: the terms
    glossary_overrides.txt   # new: where automatic matching is overridden
  enfermero_231130_json/
    ENF.json                 # gains promptTerms
    glossary.json            # new, generated
```

`glossary.txt` uses the bank's one-field-per-line record format:

```text
ID: consejo_europeo_resucitacion
TERMINO: ERC
ALIAS: European Resuscitation Council | Consejo Europeo de Resucitación
DEFINICION: Consejo Europeo de Resucitación. Publica las guías europeas de reanimación cardiopulmonar y las actualiza cada cinco años.
FUENTE: European Resuscitation Council Guidelines 2021
FUENTE_URL: https://cprguidelines.eu

ID: enfermedad_renal_cronica
TERMINO: Enfermedad renal crónica
ALIAS: ERC
DEFINICION: Daño en el riñón, o disminución de su función, que dura más de tres meses.
FUENTE: KDIGO 2012

ID: ulcera_por_presion
TERMINO: Úlcera por presión
ALIAS: úlceras por presión | UPP
DEFINICION: …
```

| Field | Required | Rules |
| --- | --- | --- |
| `ID` | yes | `snake_case`, unique. Stable once released: it may end up in stored data (terms a user has seen) and in analytics. |
| `TERMINO` | yes | What the sheet shows as its title. It also matches. |
| `ALIAS` | no | Other ways a question writes the term, separated by `\|`. Plurals and gender are written out, never derived. |
| `DEFINICION` | yes | Plain text. Paragraphs allowed; no other formatting. |
| `FUENTE` | no | The name of what supports the definition. |
| `FUENTE_URL` | no | Only with `FUENTE`, so the link always has a name. `https` only. |

`glossary_overrides.txt` overrides automatic matching, one line per question
and alias: it picks the term where an alias belongs to several, or removes a
wrong match with `-`. The middle column is the alias (or `TERMINO`) exactly as
written in `glossary.txt`, not the words of the prompt, whose case may differ.

```text
# Where automatic matching is overridden: code | alias as written in
# glossary.txt | term id, or "-" for no term.
ENF23-142 | ERC | consejo_europeo_resucitacion
ENF23-144 | ERC | consejo_europeo_resucitacion
ENF23-150 | ERC | consejo_europeo_resucitacion
ENF23-177 | ERC | enfermedad_renal_cronica
ENF23-310 | Glasgow | -
```

### 4.2 Generated files

`glossary.json` holds the terms, with their aliases since G09:

```json
{
  "terms": [
    {
      "id": "consejo_europeo_resucitacion",
      "term": "ERC",
      "definition": "Consejo Europeo de Resucitación. Publica las guías…",
      "source": "European Resuscitation Council Guidelines 2021",
      "sourceUrl": "https://cprguidelines.eu"
    }
  ]
}
```

Each question in `ENF.json` gains `promptTerms`, omitted when empty (like
`shuffleable`). Ranges are UTF-16 indices into `prompt`, like
`String.substring`. Real offsets:

```json
{
  "code": "ENF23-150",
  "prompt": "Según las recomendaciones de la ERC (European Resuscitation Council), durante las maniobras de RCP, ¿qué frecuencia de compresiones/ventilaciones debemos aplicar? Selecciona la correcta",
  "promptTerms": [
    {"term": "consejo_europeo_resucitacion", "start": 32, "end": 35},
    {"term": "rcp", "start": 95, "end": 98}
  ]
},
{
  "code": "ENF23-177",
  "prompt": "Uno de los accesos empleados en la hemodiálisis es la fístula arteriovenosa, … por la persona afectada por la ERC. …",
  "promptTerms": [
    {"term": "hemodialisis", "start": 35, "end": 47},
    {"term": "fistula_arteriovenosa", "start": 54, "end": 75},
    {"term": "enfermedad_renal_cronica", "start": 176, "end": 179}
  ]
}
```

In ENF23-150, "European Resuscitation Council" also matches, but it is the
same term as "ERC", so only "ERC" is linked (D6).

When terms in answers come, each answer gets its own `terms` next to its
`text`, with the same shape.

### 4.3 Matching rules

The compiler applies them; the app never matches.

1. Matching is by whole words; word boundaries are Unicode letters and digits,
   so "ERC" doesn't match inside "ERCP".
2. Acronyms (forms written in capitals) match exactly. Other forms ignore case
   but keep accents.
3. At each word, the longest form wins: "Escala de coma de Glasgow" before
   "Glasgow". Matches never overlap.
4. Only the first appearance of each term in a text counts.
5. An alias of one term links by itself. An alias of several terms links only
   where `glossary_overrides.txt` names the term for that question.
6. An override of `-` removes that match.

The compiler fails, naming the term or line, on what would make the output
wrong: a duplicate id; a duplicate alias within one term; a missing required
field; `FUENTE_URL` without `FUENTE` or not a valid `https` URL; an ambiguous
alias without an override in some question; an override whose alias doesn't
match in its question; and an override naming an unknown term.

It only warns about a term that appears in no question, as it warns about
unmatched codes in `non_shuffleable.txt`: definitions may be drafted before
their aliases, and terms may later be meant for answers.

### 4.4 Domain model in `quiz_questions` (pure Dart)

```dart
// lib/src/glossary/glossary_term.dart
final class GlossaryTerm extends Equatable {
  const GlossaryTerm({
    required this.id,
    required this.term,
    required this.definition,
    this.source,
    this.sourceUrl,
  });

  final String id;
  final String term;
  final String definition;
  final String? source;

  /// Only with a [source], so the link has a name.
  final Uri? sourceUrl;
}

// lib/src/glossary/glossary.dart
final class Glossary {
  /// Throws an [ArgumentError] if two terms share an id.
  factory Glossary(Iterable<GlossaryTerm> terms);

  static final empty = Glossary(const []);

  GlossaryTerm? termOf(String id);
}

// lib/src/models/question.dart
/// A glossary term in a text of a question, as UTF-16 indices into that text.
final class QuestionTerm extends Equatable {
  const QuestionTerm({required this.termId, required this.start, required this.end});

  final String termId;
  final int start;
  final int end;
}

// Question gains, validated in its factory (inside the prompt, in order,
// without overlapping):
final List<QuestionTerm> promptTerms;
```

Also, in `quiz_questions` or `quiz_question_compiler` (see the last item):

- `QuestionJsonCodec`: `promptTerms` in the schema, `decode` and `encode`.
- `GlossaryTextParser`, `GlossaryJsonCodec`, and a parser for the overrides file.
- `GlossaryMatcher`: `termsIn(String text, {required String questionCode})`.
  Only the compiler uses it.
- Since 2026-12-07 the text parsers, the matcher and the compiler live in
  `quiz_question_compiler`, which only the bank packages use (ADR 0005).
- `QuestionBankManifest`: `hasGlossary` (false by default, so PM doesn't
  change) and the paths `glossarySourcePath`, `glossaryOverridesPath`,
  `glossaryOutputPath`, `glossaryAssetKey`.
- `compileQuestionBank`: parses the glossary and overrides first, writes
  `glossary.json`, then sets `promptTerms` on each question. It checks that
  every `term` in a question exists in the glossary.
- `QuestionBankLoader.loadGlossary()`: returns `Glossary.empty` when the bank
  has none.
- A link report for reviewers: `runGlossaryReport(manifest)`, run by a
  `tools/glossary_report.dart` in each bank package next to
  `compile_question_assets.dart`. It prints each term with every prompt it
  links to, the matched words marked (`… afectada por la «ERC». …`), and which
  links come from an override. It uses the same matcher as the compiler, so
  what is approved is what ships, and it writes nothing to the repo.

### 4.5 App (`quiz_app`)

- `AppDependencies` loads the glossary with the catalog (it is small) and
  provides it like the catalog.
- A new `QuestionPrompt` widget (in `practice/widgets/`) replaces the `Text` in
  `PracticeQuestionPanel`. It turns `question.promptTerms` into
  `AppTextAnnotation`s, skipping ids the glossary doesn't know.
- Which term is open is local state of `QuestionPrompt`, not of the practice
  bloc: it doesn't affect the session.
- Tapping a term marks it `selected` and opens `GlossaryTermSheet` with
  `AppSheet.show`: the term as title, the definition, and when there is a
  source, a secondary line "Fuente: … ↗" that opens `sourceUrl`.
- New dependency: `url_launcher` in `quiz_app`, with the Android setup its
  README asks for. A link that fails to open does nothing: no error, and the
  sheet stays.
- `app_es.arb`: `glossaryTermSemanticLabel` ("{words}, ver definición") and the
  source line.
- `analytics_repository`: a `GlossaryTermOpened` event (`glossary_term_opened`,
  property `term_id`), so we know which definitions are read and where to
  invest. Term ids are content, not personal data.
- Later, from the same data: an index term → questions, so the sheet can say
  "Aparece en 4 preguntas" and offer to practice them.

Accessibility limits come from `AppAnnotatedText`: screen readers present
terms as links, but keyboard focus doesn't reach them. The definition is study
help, never the only way to answer.

## 5. Items

| ID | Work | Done when |
| --- | --- | --- |
| G01 | Glossary model and JSON codec in `quiz_questions`; text parser and overrides parser in `quiz_question_compiler` | Unit tests cover every field rule in §4.1 |
| G02 | `GlossaryMatcher` with the rules of §4.3 | Tests cover acronyms, accents, longest match, first appearance, ambiguous aliases and `-` overrides, using the ERC and UPP cases |
| G03 | `QuestionTerm`, `Question.promptTerms` and the codec | Invalid ranges are rejected; existing JSON without `promptTerms` still decodes |
| G04 | Manifest, compiler, loader and link report; `hasGlossary: true` for SCS with a small `glossary.txt` (5–10 terms) | `tool/regen.sh` writes both files; the compiler fails on each error of §4.3 and warns on unused terms; the report lists every link; `verify.sh` passes |
| G05 | `QuestionPrompt`, `GlossaryTermSheet`, `url_launcher` (with its Android setup), strings, analytics event | Widget tests: a term opens its sheet, stays selected while it shows, a source link that fails to open does nothing, and a bank without a glossary renders as today. The link opens on web and Android. Screenshot sets of PM show no change |
| G06 | ADR 0010: glossary terms are authored separately from the official text, matched by the compiler, and stored per question in generated JSON; term ids are stable | ADR merged with G04 |
| G07 | Pilot content: the 30–50 most frequent terms, drafted by an agent and reviewed by the nurse of SCS plan X01 | Definitions in `glossary.txt` and every link in the report approved, with `glossary_overrides.txt` fixed where needed; minutes per term measured |
| G08 | The rest of the terms, in batches | Agreed with the reviewer after G07 |
| G09 | **Done 2026-12-08.** A "Glosario" section in settings (only when the bank has terms) opens a page with every term A–Z under letter headers, and search through `GlossarySearch`: aliases in `glossary.json`; one `SearchDatabase` (schema 2) opened by `DriftSearchIndexes`; `GlossarySearchIndex`, `DriftGlossarySearch`, `FakeGlossarySearch`; `GlossaryBloc`, `GlossaryPage`; a screenshot journey for banks with a glossary | Searching "ulcera" or an alias finds the term; the page opens `GlossaryTermSheet` |

Progress (2026-12-07): the compiler side is in, with one term (EPOC) in the
SCS bank: model, parser, codec, matcher, `promptTerms`, manifest, compiler,
loader and ADR 0010. G05 is in too, except the analytics event, because
`quiz_analytics` isn't wired into the app yet: practice prompts underline their
terms and open `GlossaryTermSheet`, checked in the SCS web build. Missing:
`glossary_overrides.txt` (until then, a form shared by two terms fails the
compilation), the link report (G04), the analytics event, and the content (G07,
G08).

G01–G03 can go in parallel; G04 needs them; G05 needs G04. G07 can start as
soon as the format is fixed (now), since it only writes text files, but its
links can only be approved once the report of G04 exists.

## 6. Content and review

- An agent proposes candidate terms from the prompts: acronyms (about 40 real
  ones; the most frequent are OMS, VIH, ERC, EPOC, NANDA), named scales and
  methods, and multi-word clinical concepts. Acronyms are a minority; most
  useful terms are phrases, which is why aliases matter.
- The agent drafts definitions, the sources and the overrides for ambiguous
  aliases. The reviewer approves every definition before it ships, as in
  [SCS_EXPLANATIONS_PLAN.md](SCS_EXPLANATIONS_PLAN.md) X01.
- The reviewer also approves every link, reading the link report (§4.4), not
  JSON. A term underlined where it means something else (like "ERC" in
  ENF23-177) misleads as much as a wrong definition. Wrong links are fixed in
  `glossary_overrides.txt` or by narrowing an alias.
- Definitions explain the term, never the answer of a question. They stay true
  for every question where the term appears.
- Dated guidance (for example ERC guidelines that changed after 2023) says
  which version it describes, in `FUENTE`.

## 7. Quality gates

- The compiler errors of §4.3, run by `tool/regen.sh` and by the regen check of
  `verify.sh`.
- Review in the diff: a change to `glossary.txt` or `glossary_overrides.txt`
  shows the questions that gain or lose terms in `ENF.json`. Engineers read the
  diff; the nursing reviewer reads the link report.
- Bank tests: every term id in `ENF.json` exists in `glossary.json`.
- No network in CI. An optional command in `tool/` may check `FUENTE_URL`
  links now and then.

## 8. Effort

- Code (G01–G06): 2–3 days for one engineer or agent.
- Content: agent drafting is quick; review is the cost. At 1–2 minutes per term,
  50 terms is 1–2 hours of nurse time. G07 measures it.

## 9. Alternatives considered

| Alternative | Why not |
| --- | --- |
| Match terms in the app at runtime | Fast enough (a prompt has 18 words on average, 83 at most), but links would never show in a diff, and the matcher would ship in every app. Compile-time matching keeps one tested matcher and a reviewable output. |
| Store occurrences in `glossary.json`, keyed by question | The glossary would depend on the questions; ranges far from their text. Per-question storage follows `non_shuffleable.txt`. |
| Mark terms in `ENF.txt` (`[[RCP]]`) | Mixes our content with the official text, affects search, and means editing 540 questions by hand. |
| List each question's terms by hand | Doesn't scale; automatic matching plus exceptions covers it. |
| Exclusions only (`EXCLUIR` in each term) | Can't express an ambiguous alias like "ERC": it would leave ENF23-177 unlinked. The glossary also shouldn't name questions. |
| Aliases in `glossary.json` | The app never matches, so they would be unused bytes. |
| Derive plurals and gender | Spanish morphology surprises; explicit aliases are reviewable. |

## 10. Open questions

- Names: `promptTerms`, `QuestionTerm`, `glossary_overrides.txt` (renamed from
  `glossary_choices.txt` on 2026-12-06). Change them before G03 or never: term
  ids and JSON keys become part of the format.
- Where else prompts should show terms after practice: the practice summary,
  exam review and search results.
