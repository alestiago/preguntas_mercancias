import 'package:quiz_questions/quiz_questions.dart';
import 'package:test/test.dart';

void main() {
  test('offers explicit strict and nullable canonical answer lookups', () {
    final question = _question();

    expect(question.answerFor(QuestionOption.a).text, 'Respuesta A');
    expect(question.answerForOrNull(QuestionOption.a)?.text, 'Respuesta A');
    expect(question.isCorrect(QuestionOption.b), isTrue);
  });

  test('defensively copies answers', () {
    final answers = _answers();
    final question = _question(answers: answers);

    answers.clear();

    expect(question.answers, hasLength(4));
    expect(() => question.answers.clear(), throwsUnsupportedError);
  });

  test('supports value equality', () {
    expect(_question(), _question());
    expect(_question().hashCode, _question().hashCode);
  });

  test('rejects a missing answer option', () {
    expect(() => _question(answers: _answers().take(3)), throwsArgumentError);
  });

  test('rejects duplicate answer options', () {
    final answers = _answers()..[3] = _answers().first;

    expect(() => _question(answers: answers), throwsArgumentError);
  });

  group('promptTerms', () {
    const prompt = 'Paciente con EPOC y VIH';
    const epoc = QuestionTerm(termId: 'epoc', start: 13, end: 17);
    const vih = QuestionTerm(termId: 'vih', start: 20, end: 23);

    test('keeps terms inside the prompt, in order', () {
      final question = _question(prompt: prompt, promptTerms: [epoc, vih]);

      expect(question.promptTerms, [epoc, vih]);
      expect(
        prompt.substring(epoc.start, epoc.end),
        'EPOC',
        reason: 'ranges are UTF-16 indices, like substring',
      );
      expect(() => question.promptTerms.clear(), throwsUnsupportedError);
    });

    test('is empty by default', () {
      expect(_question().promptTerms, isEmpty);
    });

    test('takes part in equality', () {
      expect(
        _question(prompt: prompt, promptTerms: [epoc]),
        isNot(_question(prompt: prompt)),
      );
    });

    test('rejects terms outside the prompt, out of order or overlapping', () {
      for (final terms in [
        [const QuestionTerm(termId: 'epoc', start: 20, end: 24)],
        [const QuestionTerm(termId: 'epoc', start: 15, end: 15)],
        [vih, epoc],
        [epoc, const QuestionTerm(termId: 'vih', start: 16, end: 23)],
        [const QuestionTerm(termId: ' ', start: 13, end: 17)],
      ]) {
        expect(
          () => _question(prompt: prompt, promptTerms: terms),
          throwsArgumentError,
          reason: '$terms',
        );
      }
    });
  });

  test('rejects blank domain fields and answer text', () {
    expect(() => _question(prompt: '   '), throwsArgumentError);
    expect(
      () => _question(
        answers: [
          const QuestionAnswer(option: QuestionOption.a, text: '   '),
          ..._answers().skip(1),
        ],
      ),
      throwsArgumentError,
    );
  });
}

Question _question({
  String prompt = 'Pregunta',
  Iterable<QuestionAnswer>? answers,
  Iterable<QuestionTerm> promptTerms = const [],
}) {
  return Question(
    code: '1A01001',
    section: '1A',
    prompt: prompt,
    answers: answers ?? _answers(),
    correctOption: QuestionOption.b,
    reference: 'Norma',
    promptTerms: promptTerms,
  );
}

List<QuestionAnswer> _answers() {
  return [
    for (final option in QuestionOption.values)
      QuestionAnswer(option: option, text: 'Respuesta ${option.code}'),
  ];
}
