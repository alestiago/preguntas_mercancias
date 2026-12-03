import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/quiz_search.dart';

void main() {
  group('HighlightedText', () {
    test('cuts the text into marked and unmarked parts', () {
      final text = HighlightedText('Código de Comercio', [
        TextHighlight(0, 6),
        TextHighlight(10, 18),
      ]);

      expect(text.parts, [
        (text: 'Código', isHighlighted: true),
        (text: ' de ', isHighlighted: false),
        (text: 'Comercio', isHighlighted: true),
      ]);
    });

    test('keeps unmarked text before and after the highlights', () {
      final text = HighlightedText('la Ley 16/1987, art. 6', [
        TextHighlight(3, 6),
      ]);

      expect(text.parts, [
        (text: 'la ', isHighlighted: false),
        (text: 'Ley', isHighlighted: true),
        (text: ' 16/1987, art. 6', isHighlighted: false),
      ]);
    });

    test('plain text is one unmarked part', () {
      expect(HighlightedText.plain('Sin marcas').parts, [
        (text: 'Sin marcas', isHighlighted: false),
      ]);
      expect(HighlightedText.plain('').parts, isEmpty);
    });

    test('rejects highlights out of order, overlapping or past the end', () {
      expect(
        () => HighlightedText('abcdef', [
          TextHighlight(3, 4),
          TextHighlight(0, 1),
        ]),
        throwsArgumentError,
      );
      expect(
        () => HighlightedText('abcdef', [
          TextHighlight(0, 3),
          TextHighlight(2, 4),
        ]),
        throwsArgumentError,
      );
      expect(
        () => HighlightedText('abc', [TextHighlight(1, 4)]),
        throwsArgumentError,
      );
    });

    test('is equal by value', () {
      expect(
        HighlightedText('abc', [TextHighlight(0, 1)]),
        HighlightedText('abc', [TextHighlight(0, 1)]),
      );
    });
  });

  group('TextHighlight', () {
    test('rejects negative and empty ranges', () {
      expect(() => TextHighlight(-1, 2), throwsRangeError);
      expect(() => TextHighlight(2, 2), throwsRangeError);
      expect(() => TextHighlight(3, 2), throwsRangeError);
    });
  });
}
