import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

void main() {
  group('SegmentedText', () {
    test('cuts the text into segments inside and outside the ranges', () {
      final text = SegmentedText('Código de Comercio', [
        StringRange(0, 6),
        StringRange(10, 18),
      ]);

      expect(text.segments, [
        (text: 'Código', inRange: true),
        (text: ' de ', inRange: false),
        (text: 'Comercio', inRange: true),
      ]);
    });

    test('keeps text before and after the ranges', () {
      final text = SegmentedText('la Ley 16/1987, art. 6', [StringRange(3, 6)]);

      expect(text.segments, [
        (text: 'la ', inRange: false),
        (text: 'Ley', inRange: true),
        (text: ' 16/1987, art. 6', inRange: false),
      ]);
    });

    test('plain text is one segment outside any range', () {
      expect(SegmentedText.plain('Sin marcas').segments, [
        (text: 'Sin marcas', inRange: false),
      ]);
      expect(SegmentedText.plain('').segments, isEmpty);
    });

    test('rejects ranges out of order, overlapping or past the end', () {
      expect(
        () => SegmentedText('abcdef', [StringRange(3, 4), StringRange(0, 1)]),
        throwsArgumentError,
      );
      expect(
        () => SegmentedText('abcdef', [StringRange(0, 3), StringRange(2, 4)]),
        throwsArgumentError,
      );
      expect(
        () => SegmentedText('abc', [StringRange(1, 4)]),
        throwsArgumentError,
      );
    });

    test('is equal by value', () {
      expect(
        SegmentedText('abc', [StringRange(0, 1)]),
        SegmentedText('abc', [StringRange(0, 1)]),
      );
    });
  });

  group('StringRange', () {
    test('rejects negative and empty ranges', () {
      expect(() => StringRange(-1, 2), throwsRangeError);
      expect(() => StringRange(2, 2), throwsRangeError);
      expect(() => StringRange(3, 2), throwsRangeError);
    });
  });
}
