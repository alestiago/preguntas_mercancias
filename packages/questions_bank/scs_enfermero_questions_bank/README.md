# scs_enfermero_questions_bank

The official question list for the **Enfermera/o** (nursing) exam of the
Servicio Canario de la Salud (SCS): 540 questions, in Spanish. The
[`scs_preguntas`](../../../apps/scs_preguntas/) app shows them and cites the source.

`scsEnfermeroQuestionBank` describes the bank for the shared loader in
[`quiz_questions`](../../quiz_questions/) and the compiler in
[`quiz_question_compiler`](../../quiz_question_compiler/).

## Source

| What | Where |
| --- | --- |
| Index of all SCS question lists | [Repertorio de preguntas y temarios OEP 2016-18-estabilización](https://www3.gobiernodecanarias.org/sanidad/scs/contenidoGenerico.jsp?idCarpeta=ef9d69bb-4e38-11ee-ad2e-999944865aa9&idDocument=1d13e463-4e35-11ee-ad2e-999944865aa9) |
| Definitive lists by category | [Repertorio definitivo](https://www3.gobiernodecanarias.org/sanidad/scs/contenidoGenerico.jsp?idDocument=e9e487c7-4e37-11ee-ad2e-999944865aa9&idCarpeta=ef9d69bb-4e38-11ee-ad2e-999944865aa9) → "Grupo A/A2 Sanitario" → "Enfermera/o" |
| **Questions (this corpus)** | [Certificación repertorio definitivo de Enfermería](https://www3.gobiernodecanarias.org/sanidad/scs/content/17dc128d-9288-11ee-99c6-2947b39d0097/Certificaci%C3%B3n%20repertorio%20definitivo%20de%20Enfermer%C3%ADa.pdf) (PDF, 146 pages) |
| Approval (permanent statutory staff) | [BOC 2023/250, resolution 4274](https://www.gobiernodecanarias.org/boc/2023/250/004.html) |
| Same questions for laboral staff | [PDF](https://www3.gobiernodecanarias.org/sanidad/scs/content/154c5465-928a-11ee-99c6-2947b39d0097/Certificaci%C3%B3n%20repertorio%20definitivo%20de%20Enfermer%C3%ADa%20Laboral.pdf), approved by [BOC 2023/250, resolution 4275](https://www.gobiernodecanarias.org/boc/2023/250/005.html) |

- Certified 30/11/2023, listed on the SCS site 04/12/2023, downloaded 2026-12-01.
- Document code `05rfyqdPzWe0lJEhOp5rrBG_r0cpwlmDz`, which can be verified at
  [the Gobierno de Canarias site](https://sede.gobiernodecanarias.org/sede/verifica_doc?codigo_nde=05rfyqdPzWe0lJEhOp5rrBG_r0cpwlmDz).
- SHA-256 of the PDF: `36ed1faf37229888d11096a12582dda752b0e3052096b0df4c4d4769802bfa99`.
- The PDF is not stored here: it names and carries the signature of a person.
- The statutory and laboral lists were compared: all 540 questions, options and
  answers are identical, so one copy is kept.

**Reuse.** The [SCS legal notice](https://www3.gobiernodecanarias.org/sanidad/scs/contenidoGenerico.jsp?idDocument=ec8df846-ec92-11ec-8fe7-7df176364451&idCarpeta=bedb3cec-51ab-11de-929f-bd8858499706)
allows reproduction if the source is cited, unless stated otherwise. An app that
shows these questions must credit the Servicio Canario de la Salud / Gobierno de
Canarias. This is our reading of the notice, not legal advice.

## Contents

| Path | Role |
| --- | --- |
| `assets/enfermero_231130/ENF.txt` | Canonical questions |
| `assets/enfermero_231130/non_shuffleable.txt` | Questions whose options must keep their order |
| `assets/enfermero_231130/glossary.txt` | Terms of the prompts with their definitions, written by us (ADR 0010). Drafts until a nurse reviews them |
| `assets/enfermero_231130_json/` | Generated; apps load it. Don't edit |

After editing a source, run `fvm dart run tools/compile_question_assets.dart` from
this directory (or `tool/regen.sh`).

`enfermero_231130` is the edition: category plus certification date (YYMMDD).

The format follows `transporte_mercancias_questions_bank`, without `NORMA:`. Each record has `COD:`,
`PREGUNTA:`, `A:` to `D:` and `SOLUCION:`, one line per field, with a blank line
between records.

`ENF23-001` is question 1 of the 2023 list, up to `ENF23-540`. The SCS gives
only numbers, which a new list would reuse, so the code includes the year. Codes
become saved user data once an app ships: don't rename or reuse them.

## Glossary sources

Where to look up a term before writing its definition in `glossary.txt`, in
order of priority. Search the first tier first and go down only when it doesn't
cover the term; sources in the same tier rank equally, so pick the one closest to
the topic.

| Priority | Kind | Sources | Use for |
| --- | --- | --- | --- |
| 1 | Official public administration | [BOE](https://www.boe.es) (consolidated laws), [BOC](https://www.gobiernodecanarias.org/boc/), [EUR-Lex](https://eur-lex.europa.eu), [Ministerio de Sanidad](https://www.sanidad.gob.es) (with [eCIEmaps](https://eciemaps.sanidad.gob.es) for CIE-10-ES), [GuíaSalud](https://portal.guiasalud.es), [Servicio Canario de la Salud](https://www3.gobiernodecanarias.org/sanidad/scs/), [ISCIII](https://www.isciii.es) (Centro Nacional de Epidemiología), [AEMPS CIMA](https://cima.aemps.es), [OMS](https://www.who.int/es), [OPS](https://www.paho.org/es) | Laws and decrees, SNS and SCS organization, plans and programs, vaccine calendar, EDO, medicines, WHO definitions (salud, emergencia, promoción de la salud) |
| 2 | Academies and official terminologies | [Diccionario Panhispánico de Términos Médicos](https://dptm.es) (RANM), [DeCS/MeSH](https://decs.bvsalud.org) (BIREME/OPS), [RAE: DLE](https://dle.rae.es), [RAE: Diccionario panhispánico del español jurídico](https://dpej.rae.es) | Clinical terms, eponyms and acronyms; standard concept definitions; general and legal vocabulary |
| 3 | Scientific societies and their guidelines | [GOLD](https://goldcopd.org), [European Resuscitation Council](https://cprguidelines.eu) and [CERCP](https://www.cercp.org), [GNEAUPP](https://gneaupp.info), [CAV-AEP manual de vacunas](https://vacunasaep.org/documentos/manual/manual-de-vacunas), [NANDA International](https://nanda.org) and [NNNConsult](https://www.nnnconsult.com) (NANDA-I, NIC, NOC; by subscription) | One specialty each: EPOC, RCP, úlceras por presión and their scales, vaccines, nursing taxonomies |
| 4 | Health information from public bodies abroad and university hospitals | [MedlinePlus en español](https://medlineplus.gov/spanish/) (NLM, EE. UU.), [Clínica Universidad de Navarra: diccionario médico](https://www.cun.es/diccionario-medico) | Plain-language check of a diagnosis or test |
| 5 | Reference books and encyclopedias | Raile Alligood, *Modelos y teorías en enfermería* (Elsevier), the authors' own works (Henderson, Orem, Gordon…), [Fisterra](https://www.fisterra.com), [Encyclopaedia Britannica](https://www.britannica.com) | Nursing theorists and their models, people (Maslow, Kübler-Ross), when no source above covers the term |

Rules:

- **Write definitions in our own words.** These sources are copyrighted: cite
  them, don't copy them. NNNConsult's license forbids using its content without
  Elsevier's permission, also for AI, so never paste NANDA-I, NIC or NOC text.
- **Cite the most authoritative source that supports the definition** in
  `FUENTE`: the law in the BOE before a dictionary, a society's guideline before
  a general encyclopedia.
- `FUENTE_URL` must be `https`. A book goes in `FUENTE` without a link.
- The RANM's former Diccionario de términos médicos (dtme.ranm.es) was replaced
  in 2023 by the Diccionario Panhispánico de Términos Médicos.

## How it was extracted

1. Text was extracted from the PDF with pypdf; page headers and footers were removed.
2. Lines were joined into fields and whitespace collapsed. Nothing else was
   changed: the source's typos and odd wording are kept.
3. The result was compared with a second extractor (Apple PDFKit). Four
   questions (89, 158, 392, 446) differed only in the order PDFKit read the lines.

## Known quirks

- No legal references, topics or images. All questions are in one section, `ENF`.
  Grouping by topic would be our own work, and section codes become saved user
  data, so it is easier before the first release.
- The exam length in the manifest (30) is a placeholder: the list doesn't say it.
- Questions 492 and 495 share a prompt but have different options.
- Question 495 asks for the incorrect statement and its official answer is B,
  although D ("nunca podrá ser modificada, sustituida o revocada") looks like the
  intended one. Kept as published.
