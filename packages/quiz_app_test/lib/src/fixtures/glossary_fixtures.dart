import 'package:quiz_questions/quiz_questions.dart';

/// A glossary with one term, EPOC, which [buildQuestionWithGlossaryTerm]
/// links to.
Glossary buildGlossary() {
  return Glossary([
    GlossaryTerm(
      id: 'epoc',
      term: 'EPOC',
      definition: 'Enfermedad pulmonar obstructiva crónica.',
      source: 'GOLD 2023',
      sourceUrl: Uri.parse('https://goldcopd.org'),
    ),
  ]);
}

/// A question whose prompt mentions EPOC, the term of [buildGlossary].
Question buildQuestionWithGlossaryTerm() {
  const prompt = 'Paciente con EPOC: ¿qué vacuna no se recomienda?';
  final start = prompt.indexOf('EPOC');
  return Question(
    code: '1A01001',
    section: '1A',
    prompt: prompt,
    answers: const [
      QuestionAnswer(option: QuestionOption.a, text: 'Antigripal'),
      QuestionAnswer(option: QuestionOption.b, text: 'Antineumocócica'),
      QuestionAnswer(option: QuestionOption.c, text: 'COVID-19'),
      QuestionAnswer(
        option: QuestionOption.d,
        text: 'Virus Respiratorio Sincitial',
      ),
    ],
    correctOption: QuestionOption.d,
    promptTerms: [QuestionTerm(termId: 'epoc', start: start, end: start + 4)],
  );
}
