import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

void main() {
  group('polarityEvidenceOf', () {
    test('is negative for phrases only negative questions use', () {
      for (final prompt in [
        'Las respuestas humanas pueden ser : señale la opción INCORRECTA',
        '¿Qué afirmación es falsa?',
        'En la luxación se produce : seleccione la opción FALSA',
        'En el método científico, es FALSO que :',
        'Para una pomada oftálmica debemos tener en cuenta lo siguiente EXCEPTO :',
        '¿Cuál de las siguientes no es causa legal de disolución?',
      ]) {
        expect(
          polarityEvidenceOf(prompt),
          PolarityEvidence.negative,
          reason: prompt,
        );
      }
    });

    test('is uncertain for a negation that may belong to the scenario', () {
      for (final prompt in [
        'Si no hay pacto al respecto, ¿dónde se considera celebrado?',
        'En un contrato de compraventa, salvo pacto en contrario, ¿quién paga?',
        'NO se considera una reacción local de las vacunas:',
      ]) {
        expect(
          polarityEvidenceOf(prompt),
          PolarityEvidence.uncertain,
          reason: prompt,
        );
      }
    });

    test('is positive without any negation', () {
      expect(
        polarityEvidenceOf('¿Cuál es el plazo para reclamar?'),
        PolarityEvidence.positive,
      );
    });

    test('reads words, not parts of words', () {
      expect(
        polarityEvidenceOf('¿Cuándo se notifica la noticia?'),
        PolarityEvidence.positive,
      );
    });
  });
}
