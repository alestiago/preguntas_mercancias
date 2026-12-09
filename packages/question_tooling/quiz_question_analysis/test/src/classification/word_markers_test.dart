import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

void main() {
  group('WordMarker', () {
    test('matches words and phrases, ignoring accents and case', () {
      expect(absoluteMarker.matchesIn('Sólo en días laborables.'), {'solo'});
      expect(absoluteMarker.matchesIn('En ningún caso podrá hacerlo.'), {
        'en ningun caso',
      });
      expect(hedgeMarker.matchesIn('Puede hacerlo, salvo pacto.'), {
        'puede',
        'salvo',
      });
    });

    test('does not match inside other words', () {
      expect(absoluteMarker.matchesIn('Una solución sencilla.'), isEmpty);
    });
  });

  group('wordEditDistance', () {
    test('counts word insertions, deletions and substitutions', () {
      expect(wordEditDistance(['a', 'b', 'c'], ['a', 'b', 'c']), 0);
      expect(wordEditDistance(['a', 'b', 'c'], ['a', 'x', 'c']), 1);
      expect(wordEditDistance(['a', 'b'], ['a', 'b', 'c', 'd']), 2);
    });
  });

  group('areNearDuplicates', () {
    test('accepts answers that differ by a word or two', () {
      expect(
        areNearDuplicates(
          'El contenedor es llenado por el cargador y vaciado por el porteador.',
          'El contenedor es llenado por el porteador y vaciado por el destinatario.',
        ),
        isTrue,
      );
    });

    test('rejects identical, short or different answers', () {
      expect(
        areNearDuplicates('Lo mismo de siempre.', 'Lo mismo de siempre.'),
        isFalse,
      );
      expect(areNearDuplicates('Anual.', 'Bienal.'), isFalse);
      expect(
        areNearDuplicates(
          'Reducir los costes de las averías.',
          'Permitir la optimización del uso de la flota.',
        ),
        isFalse,
      );
    });
  });

  test('wordSimilarity is the Jaccard index', () {
    expect(wordSimilarity({'a', 'b'}, {'b', 'c'}), closeTo(1 / 3, 1e-9));
    expect(wordSimilarity({}, {}), 1);
  });
}
