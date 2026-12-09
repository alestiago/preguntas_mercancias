# transporte_mercancias_questions_bank

The versioned mercancías questions, their compiled assets, and `transporteMercanciasQuestionBank`,
the manifest that describes them. Pure Dart: the loader is shared in
[`quiz_questions`](../../quiz_questions/), and the parser and compiler in
[`quiz_question_compiler`](../../question_tooling/quiz_question_compiler/).

## Current edition and source ownership

`pm_260326` is the current bank-edition identifier. Treat the label as an
opaque corpus version; changing editions is a deliberate data update.

| Path | Role |
| --- | --- |
| `assets/pm_260326/pm1A.txt` … `pm1H.txt` | Canonical editable source for sections 1A–1H |
| `assets/pm_260326/non_shuffleable.txt` | Canonical positional-answer overrides |
| `assets/pm_260326/glossary.txt` | Terms of the prompts with their definitions and sources, written by us (ADR 0010). Drafts until a domain expert reviews them |
| `assets/pm_260326_json/*.json` | Generated, checked-in runtime assets |
| `tools/compile_question_assets.dart` | Deterministic source-to-JSON compiler |
| `tools/analyze_questions.dart` | Writes `analysis/pm_260326/report.md`, the patterns of the bank that study tips can rest on ([`quiz_question_analysis`](../../question_tooling/quiz_question_analysis/)) |
| `analysis/pm_260326/polarity.txt` | Reviewed polarity (asks for the true or the false answer) of the prompts whose wording leaves it in doubt |
| `upstream/pm_260326/` | Archival copy of the upstream text files. Nothing reads it |

Make corrections in `assets/pm_260326/`, regenerate, and review the JSON diff.
Only update `upstream/` when intentionally replacing the archived upstream
copy.

## Source format

Each text record begins with `COD:` and uses `PREGUNTA:`, answer labels
`A:` through `D:`, `SOLUCION:`, `NORMA:`, and optional
`REFERENCIA DOCTRINAL:` fields. Unlabelled non-empty lines continue the
preceding field.

Some answer text refers to positions such as “todas las anteriores.” Put one
question code per line in `non_shuffleable.txt` to preserve its source order.
Blank lines and lines beginning with `#` are ignored. Compilation warns when
an override code matches no source question; investigate that warning before
committing generated output.

Parsing and JSON schema validation are implemented by `quiz_questions`, keeping
this package focused on content.

## Compile assets

From this package directory:

```sh
fvm dart run tools/compile_question_assets.dart
```

The command compiles all eight sections into `assets/pm_260326_json`. Do not
edit generated JSON by hand. The root verification command regenerates these
files and fails on drift.

When adding a section, update the source files, the manifest
in `lib/transporte_mercancias_questions_bank.dart`, and tests together.

## Glossary sources

Where to look up a term before writing its definition in `glossary.txt`, in
order of priority. Search the first tier first and go down only when it doesn't
cover the term; sources in the same tier rank equally, so pick the one closest to
the topic. Most questions cite their law in `NORMA:`: start there.

| Priority | Kind | Sources | Use for |
| --- | --- | --- | --- |
| 1 | Spanish and EU public administration | [BOE](https://www.boe.es) (consolidated laws and its [códigos electrónicos](https://www.boe.es/biblioteca_juridica/)), [EUR-Lex](https://eur-lex.europa.eu), [Ministerio de Transportes](https://www.transportes.gob.es), [DGT](https://www.dgt.es), [Agencia Tributaria](https://sede.agenciatributaria.gob.es), [Seguridad Social](https://www.seg-social.es), [Ministerio de Trabajo](https://www.mites.gob.es), [SEPE](https://www.sepe.es), [ICAC](https://www.icac.gob.es), [DGSFP](https://dgsfp.mineco.gob.es), [Consorcio de Compensación de Seguros](https://www.consorseguros.es), [Banco de España: Portal del Cliente Bancario](https://clientebancario.bde.es), [MAPA](https://www.mapa.gob.es), [MITECO](https://www.miteco.gob.es), [European Commission: Taxation and Customs Union](https://taxation-customs.ec.europa.eu) | Laws and regulations (Código Civil and de Comercio, LOTT and ROTT, Ley 15/2009, Estatuto de los Trabajadores, tax laws, Ley Cambiaria y del Cheque, Reglamentos 561/2006 and 165/2014, Código Aduanero de la Unión); authorizations, CAP and Juntas Arbitrales; permits, ITV and road safety; taxes, customs, Intrastat and OEA; social security and employment; Plan General de Contabilidad; insurance; payment instruments; live animals; waste and noise |
| 2 | Intergovernmental organizations that own the conventions | [UNECE](https://unece.org) (CMR, TIR, ADR, ATP), [International Transport Forum](https://www.itf-oecd.org) (CEMT multilateral quota), [IMO](https://www.imo.org) (CSC) | What a convention covers and how its system works. The Spanish text of a convention ratified by Spain is in the BOE (tier 1) |
| 3 | Official dictionaries | [RAE: Diccionario panhispánico del español jurídico](https://dpej.rae.es), [RAE: DLE](https://dle.rae.es) | Legal and commercial vocabulary with no definition in a law (mora, endoso, fianza, aval) and general words |
| 4 | Bodies that publish a standard or run a system | [ICC](https://iccwbo.org) (Incoterms 2020), [ISO](https://www.iso.org) (containers, pallets), [IRU](https://www.iru.org) (manages the TIR system) | Incoterms, container and pallet standards, how TIR works in practice |
| 5 | Reference books | Textbooks of accounting, finance, marketing and logistics; preparation manuals for the competencia profesional exam | Business concepts with no legal definition (DAFO, AIDA, segmentación, VAN, ratios), when no source above covers them |

Rules:

- **Write definitions in our own words.** Cite the source; don't copy it. The
  Incoterms rules and ISO standards are copyrighted and paywalled: define the
  term from what ICC and ISO publish openly.
- **Cite the most authoritative source that supports the definition** in
  `FUENTE`: the article of the law in the BOE or EUR-Lex before a ministry page,
  a ministry page before a dictionary.
- `FUENTE_URL` must be `https`. A book goes in `FUENTE` without a link.
- The definition must match the law the questions are based on. Where a term
  means something else in another branch of law, define the sense used in the
  questions where it is linked.

## Test and analyze

```sh
fvm dart analyze
fvm dart test --test-randomize-ordering-seed=random
```

Run `fvm exec ./tool/verify.sh` from the repository root before submitting a
change.
