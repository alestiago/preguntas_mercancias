import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

void main() {
  group('metaOptionOf', () {
    test('recognises "all correct" in its usual wordings', () {
      for (final text in [
        'Todas las respuestas son correctas.',
        'Todas son correctas',
        'Todos los anteriores.',
        'Las tres respuestas anteriores son correctas.',
        'Todas las respuestas con correctas',
        'Cualquiera de las anteriores.',
      ]) {
        expect(metaOptionOf(text), MetaOption.allCorrect, reason: text);
      }
    });

    test('recognises "none correct", including "todas son incorrectas"', () {
      for (final text in [
        'Ninguna respuesta es correcta.',
        'Ninguna de las anteriores.',
        'Ninguno.',
        'Todas las respuestas son incorrectas.',
      ]) {
        expect(metaOptionOf(text), MetaOption.noneCorrect, reason: text);
      }
    });

    test('recognises combinations of options', () {
      for (final text in [
        'Las respuestas A y B son correctas.',
        'Las respuesta a y c son correctas.',
        'Las condiciones indicadas en los apartados A y B.',
        'A y C.',
      ]) {
        expect(metaOptionOf(text), MetaOption.combination, reason: text);
      }
    });

    test('leaves answers that say something of their own', () {
      for (final text in [
        'Todos los vehículos de más de 3,5 toneladas.',
        'Ninguna empresa puede hacerlo sin autorización.',
        'Un transporte y una carga.',
        'A la empresa.',
      ]) {
        expect(metaOptionOf(text), isNull, reason: text);
      }
    });
  });
}
