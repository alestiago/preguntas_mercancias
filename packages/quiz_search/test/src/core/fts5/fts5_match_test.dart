import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_search/src/core/fts5/fts5_match.dart';

String? expressionOf(String text) => Fts5Match.of(text)?.expression;

void main() {
  group('Fts5Match.of', () {
    test('makes each word a quoted prefix query', () {
      expect(expressionOf('arrendatario renta'), '"arrendatario"* "renta"*');
    });

    test('splits on anything that is not a letter or a digit', () {
      expect(
        expressionOf('Ley 16/1987, art. 6'),
        '"Ley"* "16"* "1987"* "art"* "6"*',
      );
      expect(expressionOf('1A01001'), '"1A01001"*');
    });

    test('keeps accented letters inside words', () {
      expect(expressionOf('Código de Comercio'), '"Código"* "de"* "Comercio"*');
      expect(expressionOf('año'), '"año"*');
    });

    test('turns operators and quotes into plain separators', () {
      expect(
        expressionOf('"ley" -NEAR(transporte: *mercancías^'),
        '"ley"* "NEAR"* "transporte"* "mercancías"*',
      );
      expect(
        expressionOf('ley OR transporte AND NOT carga'),
        '"ley"* "OR"* "transporte"* "AND"* "NOT"* "carga"*',
      );
    });

    test('returns null when there is nothing worth searching for', () {
      expect(expressionOf(''), isNull);
      expect(expressionOf('   '), isNull);
      expect(expressionOf('"*-:()'), isNull);
      expect(expressionOf('a'), isNull);
      expect(expressionOf('1 2 a'), isNull);
    });

    test('keeps one-character words next to longer ones', () {
      expect(expressionOf('art 6'), '"art"* "6"*');
    });

    test('binds the expression as a variable', () {
      expect(Fts5Match.of('ley')!.variable.value, '"ley"*');
    });
  });
}
