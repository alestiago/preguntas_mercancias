import 'package:quiz_question_compiler/quiz_question_compiler.dart';
import 'package:test/test.dart';

void main() {
  test('parses an example txt question', () async {
    const source = '''
COD: 1A01001
PREGUNTA: Si a una empresa de transportes, propietaria de unas naves industriales, el arrendatario le adeuda varias mensualidades de renta, ¿cómo debe proceder para cobrarlas?
A: Formulando la oportuna reclamación ante la correspondiente Junta Arbitral de Transportes.
B: Formulando la oportuna reclamación ante los Tribunales de Justicia.
C: Formulando la oportuna reclamación en la Asociación de Propietarios e Inquilinos.
D: Cerrando las naves y solicitando la subasta judicial de los bienes contenidos en ellas.
SOLUCION: B
NORMA: RD 1211/1990, art. 6
''';

    final questions = await const QuestionTextParser().parse(
      source,
      section: '1A',
    );

    final question = questions.single;
    expect(question.code, '1A01001');
    expect(question.section, '1A');
    expect(question.correctOption, QuestionOption.b);
    expect(question.answers, hasLength(4));
    expect(
      question.correctAnswer.text,
      'Formulando la oportuna reclamación ante los Tribunales de Justicia.',
    );
    expect(question.reference, 'RD 1211/1990, art. 6');
    expect(question.shuffleable, isTrue);
  });

  test('marks questions listed as non-shuffleable', () async {
    const source = '''
COD: 1A01001
PREGUNTA: Pregunta de ejemplo.
A: Incorrecta.
B: Correcta.
C: Todas las anteriores.
D: Ninguna de las anteriores.
SOLUCION: B
NORMA: RD 1211/1990, art. 6
''';

    final parser = QuestionTextParser(nonShuffleableCodes: {'1A01001'});
    final questions = await parser.parse(source, section: '1A');

    expect(questions.single.shuffleable, isFalse);
  });
}
