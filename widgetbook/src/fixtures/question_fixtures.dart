part of 'widgetbook_fixtures.dart';

Question _question({int index = 1, String section = '1A', String? prompt}) {
  return Question(
    code: '$section-${index.toString().padLeft(3, '0')}',
    section: section,
    prompt:
        prompt ??
        '¿Qué documentación debe acompañar a la mercancía durante el '
            'transporte?',
    answers: const [
      QuestionAnswer(
        option: QuestionOption.a,
        text: 'Únicamente la factura comercial.',
      ),
      QuestionAnswer(
        option: QuestionOption.b,
        text: 'Una autorización verbal del expedidor.',
      ),
      QuestionAnswer(
        option: QuestionOption.c,
        text: 'La documentación exigida por la normativa aplicable.',
      ),
      QuestionAnswer(
        option: QuestionOption.d,
        text: 'Ningún documento cuando el trayecto sea nacional.',
      ),
    ],
    correctOption: QuestionOption.c,
    reference: 'Ley 16/1987, artículo 47',
    doctrinalReference: 'Referencia de ejemplo para Widgetbook.',
  );
}

Question _longQuestion() => _question(
  prompt:
      'En un supuesto de transporte nacional con varias operaciones de carga, '
      'descarga y tránsito, ¿qué documentación debe conservar el conductor '
      'para acreditar el cumplimiento de todas las obligaciones aplicables '
      'durante el trayecto completo?',
);

Question _longCodeQuestion() => _question(section: 'SECCION-MUY-LARGA');

QuestionAnswerPresentation _presentation(
  Question question, {
  bool shuffled = false,
}) {
  return QuestionAnswerPresentation.forSession(
    question,
    shuffleAnswers: shuffled,
    random: Random(7),
  );
}

Widget _verdictBanner({required bool correct}) {
  final question = _question();
  return AnswerVerdictBanner(
    key: ValueKey(correct),
    question: question,
    answerPresentation: QuestionAnswerPresentation.inSourceOrder(question),
    selectedOption: correct
        ? question.correctOption
        : QuizAppFixtures.wrongOptionFor(question),
  );
}
