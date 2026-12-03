import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/src/database/fts5_query.dart';

void main() {
  group('fts5QueryFor', () {
    test('makes each word a quoted prefix query', () {
      expect(fts5QueryFor('arrendatario renta'), '"arrendatario"* "renta"*');
    });

    test('splits on anything that is not a letter or a digit', () {
      expect(
        fts5QueryFor('Ley 16/1987, art. 6'),
        '"Ley"* "16"* "1987"* "art"* "6"*',
      );
      expect(fts5QueryFor('1A01001'), '"1A01001"*');
    });

    test('keeps accented letters inside words', () {
      expect(fts5QueryFor('Código de Comercio'), '"Código"* "de"* "Comercio"*');
      expect(fts5QueryFor('año'), '"año"*');
    });

    test('turns operators and quotes into plain separators', () {
      expect(
        fts5QueryFor('"ley" -NEAR(transporte: *mercancías^'),
        '"ley"* "NEAR"* "transporte"* "mercancías"*',
      );
      expect(
        fts5QueryFor('ley OR transporte AND NOT carga'),
        '"ley"* "OR"* "transporte"* "AND"* "NOT"* "carga"*',
      );
    });

    test('returns null when there is nothing worth searching for', () {
      expect(fts5QueryFor(''), isNull);
      expect(fts5QueryFor('   '), isNull);
      expect(fts5QueryFor('"*-:()'), isNull);
      expect(fts5QueryFor('a'), isNull);
      expect(fts5QueryFor('1 2 a'), isNull);
    });

    test('keeps one-character words next to longer ones', () {
      expect(fts5QueryFor('art 6'), '"art"* "6"*');
    });
  });
}
