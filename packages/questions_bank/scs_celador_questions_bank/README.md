# scs_celador_questions_bank

The 300 official **Celador/a** questions for the Servicio Canario de la Salud
(SCS) 2022 selection process. The Dart manifest `scsCeladorQuestionBank`
describes one section, `CEL`, for the [shared loader](../../quiz_questions/)
and [compiler](../../question_tooling/quiz_question_compiler/).

## Source

- Servicio Canario de la Salud, Gobierno de Canarias.
  [Definitive repertory](https://www3.gobiernodecanarias.org/sanidad/scs/contenidoGenerico.jsp?idDocument=e9e487c7-4e37-11ee-ad2e-999944865aa9&idCarpeta=ef9d69bb-4e38-11ee-ad2e-999944865aa9),
  under “Otras Agrupaciones Profesionales” → “Celador”.
- [Certificación repertorio definitivo Celador](https://www3.gobiernodecanarias.org/sanidad/scs/content/54c5ec1f-a622-11ee-9983-4bf17d6919d2/4.%20Certificaci%C3%B3n%20repertorio%20definitivo%20Celador.pdf)
  (75 pages), signed 28 December 2023 and listed 29 December 2023.
  [Verify the document](https://sede.gobiernodecanarias.org/sede/verifica_doc?codigo_nde=0vxb_LMlrpvb5ZBEfQ_DD0rEeBczzMNvu).
- PDF SHA-256 `42f8bd42d6e1e6f396e797b347da871804b12235cc9a147aa20eb80c91e0de3c`.
  The signed PDF stays outside the repository. Credit the SCS and Gobierno
  de Canarias when displaying the questions.

The [call for applications](https://www.gobiernodecanarias.org/boc/2022/255/065.html)
(base novena, [table on p. 55889](https://sede.gobiernodecanarias.org/boc/boc-a-2022-255-4199.pdf#page=15))
sets 50 questions in 90 minutes. Each correct answer earns 60/50 points.
Wrong and blank answers earn zero. The shared exam model has no countdown
or reserve draw. The PDF header mentions seven reserve questions without
identifying any of the 300 as reserves. All 300 are eligible for practice.

## Edition and maintenance

`celador_231228` uses the signature date. `CEL23-001` through `CEL23-300`
follow the published numbering. The bank ID, section and codes become user
data once released. Use a new edition and prefix for a new list.

- `assets/celador_231228/CEL.txt` contains the official prompts, options and
  keys. Extraction with pypdf and PDFium agreed after removing running
  headers, page numbers and signatures and normalizing whitespace. Preserve
  the published wording, including typos.
- `assets/celador_231228/non_shuffleable.txt` keeps answers in order when
  one refers to the others by letter or collectively.
- `analysis/celador_231228/polarity.txt` records which prompts ask for the
  exception. Run `fvm dart run tools/analyze_questions.dart --polarity-candidates`
  from this package to check for unreviewed prompts.

From the repository root, regenerate the JSON and analysis report and run
the package checks with

```sh
fvm exec ./tool/regen.sh scs_celador_questions_bank
fvm exec ./tool/verify.sh --only scs_celador_questions_bank
```

## Glossary sources

Use the [nursing bank's source order](../scs_enfermero_questions_bank/README.md#glossary-sources)
for shared clinical vocabulary. Check that the term means the same thing in
the Celador/a prompt and verify its original source before reusing a definition.

Start at the first tier that covers the concept. Within a tier, choose the
source closest to the question and its jurisdiction.

| Priority | Where to look | What to check |
| --- | --- | --- |
| 1 | [BOE](https://www.boe.es/), [BOC](https://www.gobiernodecanarias.org/boc/), [EUR-Lex](https://eur-lex.europa.eu/), [SCS](https://www3.gobiernodecanarias.org/sanidad/scs/), [Ministerio de Sanidad](https://www.sanidad.gob.es/), [GuíaSalud](https://portal.guiasalud.es/), [INSST](https://www.insst.es/), [AEMPS](https://cima.aemps.es/), [OMS](https://www.who.int/es), [OPS](https://www.paho.org/es) | Legal definitions, local responsibilities, hospital protocols, patient and worker safety, medicines and public health. |
| 2 | [DPTM](https://dptm.es/) (RANM), [DeCS/MeSH](https://decs.bvsalud.org/es/), [DLE](https://dle.rae.es/), [DPEJ](https://dpej.rae.es/) | Clinical terms, acronyms, communication, general and legal vocabulary. |
| 3 | [SEMES](https://www.semes.org/), [SEFH](https://www.sefh.es/), [GS1 Spain](https://www.gs1es.org/estandares-gs1-identificar/gtin/) | Specialist guidance on emergencies, hospital pharmacy or supply identification. |
| 4 | [MedlinePlus en español](https://medlineplus.gov/spanish/), [Clínica Universidad de Navarra](https://www.cun.es/diccionario-medico) | Plain-language explanations of clinical concepts and tests. |
| 5 | Specialist handbooks and original works | For gaps such as communication models. Give the author, title, edition and page or chapter. |

### Starting points by topic

Numbers refer to this edition's prompts, e.g. 028 is `CEL23-028`. Follow
each link to the relevant article, entry or section before citing it.

| Topic | Examples | First references |
| --- | --- | --- |
| Duties of a celador/a | 028, 039, 109 | [Orden de 5 de julio de 1971, art. 14](https://www.boe.es/diario_boe/txt.php?id=BOE-A-1971-913), [Ley 55/2003, disposición transitoria sexta](https://www.boe.es/buscar/act.php?id=BOE-A-2003-23101) and applicable SCS rules |
| Patient information and clinical records | 005, 168, 172 | [Ley 41/2002, arts. 3–5 and 14–18](https://www.boe.es/buscar/act.php?id=BOE-A-2002-22188) |
| Patient transfers and workplace safety | 063, 067, 214, 216 | [INSST on patient handling](https://www.insst.es/materias/riesgos/riesgos-ergonomicos/carga-fisica/movilizacion-y-transferencia-de-personas), [Real Decreto 513/2017 on fire protection systems](https://www.boe.es/buscar/act.php?id=BOE-A-2017-6606) and the hospital's evacuation plan for fire procedures |
| Infection prevention | 100, 235, 239 | [SNS hand hygiene programme](https://seguridaddelpaciente.sanidad.gob.es/practicasSeguras/higieneDeManos/programa.htm), [OPS transmission precautions](https://www.paho.org/sites/default/files/Prevencion-Enfermedades-Infecciosas-atencion-primaria.pdf#page=119) and the applicable SCS protocol |
| Mortuary terminology | 104, 106 | [Canarias, Decreto 132/2014 de Sanidad Mortuoria](https://www.gobiernodecanarias.org/boc/2015/004/001.html) |
| Pharmacy and animal facilities | 127, 130, 135 | [AEMPS pharmacovigilance](https://www.aemps.gob.es/medicamentos-de-uso-humano/farmacovigilancia-de-medicamentos-de-uso-humano/), [OPS on unit doses](https://www.sefh.es/bibliotecavirtual/ops/sdmdu.pdf), [Real Decreto 53/2013](https://www.boe.es/buscar/act.php?id=BOE-A-2013-1337) |
| Stores and inventory | 147, 150, 153 | [BOE, Organización y gestión de almacenes](https://www.boe.es/diario_boe/txt.php?id=BOE-A-2011-9927) and GS1 Spain for product identifiers |
| Emergencies and transport | 272, 280, 283 | [Servicio de Urgencias Canario](https://www.gsccanarias.com/gsc/servicios/servicio-de-urgencia-canario/), [Real Decreto 836/2012 on ambulances](https://www.boe.es/buscar/act.php?id=BOE-A-2012-7655) |

### Writing and checking entries

The [glossary](assets/celador_231228/glossary.txt) contains Spanish study
definitions. They are separate from the official SCS text and pending
professional review. The [generated report](analysis/celador_231228/report.md#glossary_coverage)
tracks how many prompts link to them.

1. Add a record with `ID`, `TERMINO`, optional `ALIAS`, `DEFINICION`, `FUENTE`
   and optional `FUENTE_URL`, one field per line. Keep `CEL.txt` verbatim.
   Choose a stable `snake_case` ID and separate aliases with `|`. Check the
   context of every match, particularly acronyms such as EPI in fire safety.
2. Write a short Spanish definition in your own words. Explain the term in
   context without giving away the answer. When a question names an older
   rule, check the text it cites and distinguish it from current guidance.
3. In `FUENTE`, identify the institution, work and relevant article or section.
   Use `FUENTE_URL` for the direct HTTPS link. A print reference can omit
   the URL. Leave unresolved terms out of the compiled glossary.
4. Regenerate and test with the commands above. Review `promptTerms` in
   `CEL.json` for missed or ambiguous matches and check `glossary.json`
   for the definition and source. The compiler matches whole words in prompts,
   respects accents and acronym case, prefers the longest match and links only
   the first occurrence of each term ([ADR 0010](../../../docs/decisions/0010-glossary-terms.md)).
