part of 'widgetbook_fixtures.dart';

const _glossaryPrompt =
    'En los pacientes diagnosticados de EPOC con bajo riesgo de agudizaciones '
    'se recomienda vacunación: señale la opción INCORRECTA';

final _glossary = Glossary([
  GlossaryTerm(
    id: 'epoc',
    term: 'EPOC',
    definition:
        'Enfermedad pulmonar obstructiva crónica. Enfermedad del pulmón con '
        'síntomas respiratorios crónicos que obstruyen el flujo de aire de '
        'forma persistente. Su principal factor de riesgo es el tabaco.',
    source: 'GOLD, informe 2023',
    sourceUrl: Uri.parse('https://goldcopd.org'),
  ),
]);

Question _questionWithGlossaryTerm() {
  final question = _question(prompt: _glossaryPrompt);
  final start = _glossaryPrompt.indexOf('EPOC');
  return Question(
    code: question.code,
    section: question.section,
    prompt: question.prompt,
    answers: question.answers,
    correctOption: question.correctOption,
    promptTerms: [QuestionTerm(termId: 'epoc', start: start, end: start + 4)],
  );
}
