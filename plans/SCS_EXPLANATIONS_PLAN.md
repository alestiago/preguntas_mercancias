---
status: draft
updated: 2026-12-06
issue: none yet
---

# Plan: real explanations for the SCS nursing questions

First step: definitions of the terms in the prompts, in
[GLOSSARY_PLAN.md](GLOSSARY_PLAN.md). Explanations of answers come after it
and reuse its reviewer (X01) and its authored-file pattern.

Prepared on 2026-12-03. This plan covers the 540 questions of
`scs_enfermero_questions_bank` (edition `enfermero_231130`). It reuses the
principles of [QUESTION_EXPLANATIONS_PLAN.md](QUESTION_EXPLANATIONS_PLAN.md)
(written for `transporte_mercancias_questions_bank`) and says where SCS differs. Item IDs are `X01`…

## 1. Where we are

After answering, the SCS app shows only the verdict:
"Correcta" or "Incorrecta · Era la C"
([answer_feedback.dart](../packages/quiz_app/lib/src/practice/widgets/answer_feedback.dart)).
PM questions add a "Norma: …" line from the bank's `NORMA:` field. SCS questions
have no such field: the official PDF gives only prompt, options and key. So a
student who fails a question learns *which* option was right, never *why*, and
has nowhere to look it up.

What the bank contains (text scan of `ENF.txt`, 2026-12-03):

| Fact | Count | Consequence |
| --- | ---: | --- |
| Questions | 540 | Small enough for full human review (PM has 4,475) |
| Ask for the INCORRECT / FALSE statement | ~144 | The "correct" key is a false claim. The explanation must say why it is false *and* why the other three are true |
| Options that refer to others ("Todas…", "Ninguna…") | 93 (`non_shuffleable.txt`) | Explanations must cover each listed item, not just the summary option |
| Cite a law, decree or statute | ~32 | BOE/BOC sources, the PM pipeline applies |
| Depend on dated guidance (vaccine calendar of Canarias, ERC resuscitation guidelines, SCS programmes) | dozens | The key is right *as of 30/11/2023*; guidance may have changed since |
| Known doubtful keys | at least 2 (495 in the README; 006, where the options mislabel Maslow's levels) | Need an explicit "disputed key" treatment |

Topics are mixed and not grouped: nursing methodology (Gordon, Henderson, Orem,
Alfaro, NANDA-NIC-NOC), adult and paediatric clinical care, pharmacology,
scales, resuscitation, maternal health, public health and vaccines,
epidemiology and statistics, health management of the SCS, and law (Ley General
de Sanidad, autonomía del paciente, Estatuto Marco, Decreto 13/2006 canario,
violencia de género, prevención de riesgos laborales).

## 2. Goal

Each question gets a **short, self-contained explanation in Spanish**, written by
us, reviewed by a qualified nurse, and shown after answering. It is not part of
the official bank and is labelled as ours.

An explanation answers four things, in this order:

1. **The concept.** The rule, definition, value or classification the question
   tests, stated so it makes sense without the question.
2. **Why the key is right.** Named by its content, never by letter: options are
   shuffled (only the 93 non-shuffleable questions keep their order, and even
   there letters are avoided).
3. **Why the others are wrong**, one short clause each, when that teaches
   something. Mandatory for "señale la INCORRECTA" questions and for
   "Todas/Ninguna" options.
4. **Source and date.** What it is based on (guideline, law, classification,
   textbook concept) and the edition. When the source has changed since the
   2023 certification, a separate note says what changed. The key is never
   changed: the exam is graded with this list.

Target length 50–120 words. A calculation or statistics question shows the
reasoning step by step.

### Examples (drafts, not reviewed)

**ENF23-004**, Glasgow (key: "Valora la apertura de ojos, la respuesta motora y
la respuesta verbal"):

> La escala de coma de Glasgow mide el nivel de conciencia con tres respuestas:
> apertura ocular (1–4 puntos), respuesta verbal (1–5) y respuesta motora (1–6).
> La puntuación total va de 3 a 15, no de 0 a 10. No valora fuerza muscular ni
> reflejos, y se usa en el traumatismo craneoencefálico y otras alteraciones de
> la conciencia, no para valorar una lesión medular.
>
> *Fuente: Teasdale y Jennett, 1974.*

**ENF23-150**, RCP (key: "30 compresiones / 2 ventilaciones"): the explanation
states the 30:2 ratio for adult basic life support with one or two rescuers,
explains why "depende del número de reanimadores" is the paediatric
healthcare-provider rule (15:2 with two rescuers), and cites ERC 2021. Before
approval, check the ERC 2025 guidelines and add a change note if they differ.

**ENF23-006**, Maslow (key: "Segundo nivel: seguridad"): standard Maslow puts
physiological needs, including temperature, at the first level, and the options
number the levels oddly. The record gets status `disputed_key`. The app shows
the official key, an honest note ("La clave oficial es esta; en la pirámide
habitual de Maslow las necesidades fisiológicas están en la base…") and, if
found, the source the examiners likely used. We never invent a justification to
make a doubtful key look right (log entry 2026-09-19).

## 3. Decisions to make first

| ID | Question | Recommendation |
| --- | --- | --- |
| X01 | Who reviews? | A qualified nurse (ideally one who prepared this exam) approves every explanation. Drafts by an agent are fine; publishing unreviewed text in a study app for healthcare staff is not. |
| X02 | Frame for dated guidance | Explain the 2023 key and add a "Novedad" note when guidance has changed. The user must answer the exam with the key, but should know current practice. |
| X03 | Shared with PM? | Yes. One explanation model, codec and UI in shared packages, used by both banks. SCS goes first: 540 questions, no legal-version pipeline needed for most, so it proves the format and the UI cheaply. Update the PM plan to match the shared schema once X05 is settled. |
| X04 | Topic sections | Out of scope here, but the topic tagging in X06 is exactly the work the README asks for before the first release (section codes become user data). Decide whether to turn tags into sections *before* the SCS app ships. |

## 4. Design

### Data

Explanations live next to the bank but separate from the official text, so
regenerating questions never touches them and the official corpus stays
verbatim (bank CLAUDE.md: "the official PDF wins").

```text
packages/questions_bank/scs_enfermero_questions_bank/assets/
  enfermero_231130/
    ENF.txt                 # official, unchanged
    explanations.txt        # authored by us: the source of truth
  enfermero_231130_json/
    ENF.json
    explanations.json       # generated by the compiler; never edited
```

`explanations.txt` uses the same one-field-per-line record format as the bank,
so it is easy to diff and review:

```text
COD: ENF23-004
HASH: 3f9a…                 # hash of prompt + options + key it was written for
ESTADO: approved            # draft | approved | disputed_key | stale
TEMA: Valoración neurológica
EXPLICACION: La escala de coma de Glasgow mide…
FUENTE: Teasdale G, Jennett B. Lancet 1974.
NOVEDAD:                    # optional: what changed after 30/11/2023
REVISION: <reviewer initials>, 2026-12-10
```

X05: confirm this format against the PM plan's JSON records. Both should
compile to the same JSON schema; PM's heavier evidence fields can be optional.

### Shared code (respecting ADR 0005 and 0007)

- `quiz_questions` (pure Dart): `QuestionExplanation` model, text parser, JSON
  codec and schema, staleness check by `HASH`. `QuestionBankManifest` declares
  whether the bank has explanations; the compiler builds `explanations.json`
  and fails on unknown codes, duplicates, or text that names an option by letter.
- `quiz_app`: loads explanations lazily per question (they are not needed to
  start a session). Features never ask which app they are in: a bank without
  explanations, or a question without an approved one, shows exactly today's UI.
- `ui_kit`: a generic expandable note component (`AppExpandableNote` or
  similar, with its style and story) below the verdict, in practice, the
  practice summary and the exam result review. The "Norma" line moves inside it
  when both exist.
- Only `approved` and `disputed_key` records reach the app. `stale` (question
  hash changed) and `draft` are dropped by the compiler.
- A short line in `app_es.arb`: "Explicación elaborada por la app, no oficial."
- A new ADR: explanations are authored, reviewed, versioned by question
  hash, separate from the official bank, and never change a key.

## 5. How the content is produced

The PM plan builds a retrieval pipeline because every PM question cites a legal
article. SCS questions cite nothing, and most rest on clinical concepts, so a
pipeline would not pay off for 540 questions. Instead:

1. **Classify (X06).** An agent tags every question with a topic and a source
   family: methodology/theory, clinical care, pharmacology, scale, guideline
   (dated), vaccine calendar (dated), epidemiology/statistics, SCS management,
   law. A human checks the tags. Output: the `TEMA` field and a list of dated
   questions.
2. **Source registry (X07).** One list of the sources actually used, with
   edition and date: NANDA-I 2021–2023 and NIC/NOC editions in force in 2023,
   ERC 2021 (and 2025 for change notes), Calendario de vacunación de Canarias
   2023 (and current), BOE/BOC consolidated laws, Ministerio de Sanidad and WHO
   documents, SCS programme documents. Textbooks are cited by edition. We never
   quote text we haven't read, and we never quote copyrighted books at length.
3. **Draft in topic batches (X08).** An agent drafts ~50 questions per batch,
   one topic at a time, with web search for the source, following the four-part
   template. It must be able to abstain and mark `disputed_key` instead of
   rationalising a key.
4. **Review (X09).** The nurse reviewer reads question, all options, key, draft
   and source together, and approves, edits or disputes. Batching by topic
   makes this faster and more consistent.
5. **Check official corrections (X10).** Look for SCS errata or resolved
   challenges to the 2023 list before calling any key disputed.

## 6. Quality gates

Automated (compiler + tests, run by `tool/verify.sh`):

- Every record's code exists in the bank; no duplicates.
- `HASH` matches the current question, otherwise the record is `stale`.
- No references to option letters ("la A", "opción B", "respuesta C").
- Approved records have `EXPLICACION`, `FUENTE` and `REVISION`.
- A coverage report: approved / disputed / draft / missing, by topic.
- App: shuffled options still read correctly; a missing explanation shows
  today's UI; the expandable note has a Widgetbook story and golden screenshot.

Editorial checklist per explanation: answers the actual question; doesn't
contradict the key without the disputed note; says why each wrong option is
wrong where required; makes sense without opening the source; uses the source
edition in force at 30/11/2023; Spanish clear for a nursing student.

## 7. Phases

| Phase | Work | Exit condition |
| --- | --- | --- |
| P0 | Decide X01–X04 and X05 | Reviewer named; frame agreed |
| P1 | Shared code: model, parser, codec, compiler checks, loader, UI component, a new ADR | An explanation for one question shows in the SCS app on web and Android; `verify.sh` passes |
| P2 | Pilot: tag all 540 (X06), draft and review 40 questions across every topic, including 006, 150, 405, 495 and five "INCORRECTA" ones | Reviewer minutes per question measured; template adjusted |
| P3 | Remaining ~500 in ~10 topic batches | All 540 records exist; each approved or disputed |
| P4 | Release | Coverage report at 100 % accounted for; disclaimer and credits in place |
| P5 | Maintenance | A new SCS list reuses explanations only where the question hash matches; dated questions re-checked once a year |

Partial releases are fine: questions without an approved explanation simply look
as they do today.

## 8. Effort

- Code (P1): 2–3 days for one engineer/agent.
- Drafting: agent time, about one session per 50-question batch.
- Review: 540 × 3–6 minutes ≈ **27–54 hours** of nurse time, plus research on
  disputed keys. This is the real cost and the critical path; measure it in P2.

## 9. Alternatives considered

| Alternative | Why not |
| --- | --- |
| Keep the verdict only | It is what users already call "too basic" |
| Show a source line only (like PM's "Norma") | SCS has no citations to show, and a citation alone doesn't explain |
| Generate explanations live with an LLM | The app is offline; answers would vary and be unreviewed |
| Publish agent drafts without review | Health content for professionals; a wrong explanation is worse than none |
| Put explanations into `ENF.txt` | Mixes our text with the verbatim official list |
| Reuse the full PM retrieval pipeline | Built for article-level legal citations; overkill for ~500 clinical questions. Only the ~32 legal questions borrow its BOE approach |
