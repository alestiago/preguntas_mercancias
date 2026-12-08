import 'package:dart_kit/dart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/src/core/fts5/fts5_marked.dart';

const _start = Fts5Marked.start;
const _end = Fts5Marked.end;

void main() {
  group('Fts5Marked', () {
    group('segmentedText', () {
      test('drops the markers and keeps what they marked as ranges', () {
        expect(
          const Fts5Marked('la ${_start}ley$_end de ${_start}transporte$_end')
              .segmentedText,
          SegmentedText('la ley de transporte', [
            StringRange(3, 6),
            StringRange(10, 20),
          ]),
        );
      });

      test('is plain text when nothing is marked', () {
        expect(
          const Fts5Marked('sin marcas').segmentedText,
          SegmentedText('sin marcas', const []),
        );
      });

      test('ignores empty marks and closes an unclosed one at the end', () {
        expect(
          const Fts5Marked('a$_start$_end b ${_start}cd').segmentedText,
          SegmentedText('a b cd', [StringRange(4, 6)]),
        );
      });
    });

    group('matchedText', () {
      test('is the segmented text when something matched', () {
        expect(
          const Fts5Marked('${_start}Ley$_end 16/1987').matchedText,
          SegmentedText('Ley 16/1987', [StringRange(0, 3)]),
        );
      });

      test('is null when nothing matched', () {
        expect(const Fts5Marked('Ley 16/1987').matchedText, isNull);
      });
    });

    test('split cuts the marked text at each separator', () {
      expect(const Fts5Marked('uno\n${_start}dos$_end').split('\n'), [
        const Fts5Marked('uno'),
        Fts5Marked('${_start}dos$_end'),
      ]);
    });
  });
}
