part of 'quiz_app_fixtures.dart';

QuestionOption _wrongOptionFor(Question question) {
  return QuestionOption.values.firstWhere(
    (option) => option != question.correctOption,
  );
}

List<Question> _questions() {
  return [
    Question(
      code: '1A01001',
      section: '1A',
      prompt: 'Primera pregunta',
      answers: _answers,
      correctOption: QuestionOption.b,
      reference: 'Norma primera',
    ),
    Question(
      code: '1A01002',
      section: '1A',
      prompt: 'Segunda pregunta',
      answers: _answers,
      correctOption: QuestionOption.a,
      reference: 'Norma segunda',
    ),
  ];
}

List<Question> _homeQuestions() {
  return [
    ..._questions(),
    Question(
      code: '1A01003',
      section: '1A',
      prompt: 'Tercera pregunta',
      answers: _answers,
      correctOption: QuestionOption.d,
      reference: 'Norma tercera',
    ),
  ];
}

Question _longQuestion() {
  return Question(
    code: '1A01999',
    section: '1A',
    prompt: List.filled(
      12,
      'Pregunta larga para comprobar que el contenido puede desplazarse.',
    ).join(' '),
    answers: const [
      QuestionAnswer(
        option: QuestionOption.a,
        text: 'Respuesta A con suficiente texto para ocupar varias lineas.',
      ),
      QuestionAnswer(
        option: QuestionOption.b,
        text: 'Respuesta B con suficiente texto para ocupar varias lineas.',
      ),
      QuestionAnswer(
        option: QuestionOption.c,
        text: 'Respuesta C con suficiente texto para ocupar varias lineas.',
      ),
      QuestionAnswer(
        option: QuestionOption.d,
        text: 'Respuesta D con suficiente texto para ocupar varias lineas.',
      ),
    ],
    correctOption: QuestionOption.a,
    reference: 'Norma larga',
  );
}

List<Question> _reviewQuestions() {
  return [
    Question(
      code: '1A01001',
      section: '1A',
      prompt: 'Pregunta 1A',
      answers: _answers,
      correctOption: QuestionOption.b,
      reference: 'Norma primera',
    ),
    Question(
      code: '1B01001',
      section: '1B',
      prompt: 'Pregunta 1B',
      answers: _answers,
      correctOption: QuestionOption.b,
      reference: 'Norma segunda',
    ),
  ];
}

Future<List<Question>> _loadReviewQuestions(String? section) async {
  final questions = _reviewQuestions();
  return section == null
      ? questions
      : questions
            .where((question) => question.section == section)
            .toList(growable: false);
}

List<Question> _manyQuestions(int count) {
  return List<Question>.generate(count, (index) {
    final questionNumber = index + 1;
    return Question(
      code: '1A${questionNumber.toString().padLeft(5, '0')}',
      section: '1A',
      prompt: 'Pregunta $questionNumber',
      answers: _answers,
      correctOption: QuestionOption.a,
      reference: 'Norma',
    );
  });
}

List<Question> _simulacroQuestions() {
  return [
    for (final section in _questionBank.sections.map((item) => item.code))
      for (var questionNumber = 1; questionNumber <= 8; questionNumber += 1)
        Question(
          code: '$section${questionNumber.toString().padLeft(5, '0')}',
          section: section,
          prompt: '$section pregunta $questionNumber',
          answers: _answers,
          correctOption: QuestionOption.a,
          reference: 'Norma',
        ),
  ];
}

const _answers = [
  QuestionAnswer(option: QuestionOption.a, text: 'Respuesta A'),
  QuestionAnswer(option: QuestionOption.b, text: 'Respuesta B'),
  QuestionAnswer(option: QuestionOption.c, text: 'Respuesta C'),
  QuestionAnswer(option: QuestionOption.d, text: 'Respuesta D'),
];
