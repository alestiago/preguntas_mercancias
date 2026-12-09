import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

void main() {
  group('numericOptionOf', () {
    test('reads digits, decimals, thousands and number words', () {
      expect(numericOptionOf('15 días.')?.value, 15);
      expect(numericOptionOf('3,5 toneladas')?.value, 3.5);
      expect(numericOptionOf('15.000 euros.')?.value, 15000);
      expect(numericOptionOf('Cinco fases')?.value, 5);
      expect(numericOptionOf('En un 0,5 %.')?.value, 0.5);
    });

    test('keeps the unit, folded', () {
      expect(numericOptionOf('15 Días.')?.unit, 'dias');
      expect(numericOptionOf('20 %')?.unit, '%');
    });

    test('rejects answers that say more than a quantity', () {
      expect(numericOptionOf('15 días desde la recepción del envío.'), isNull);
      expect(numericOptionOf('El transportista.'), isNull);
    });
  });

  group('rankableNumericOptions', () {
    test('ranks four quantities in the same unit', () {
      final options = rankableNumericOptions([
        '6 meses.',
        '3 meses.',
        '12 meses.',
        '36 meses.',
      ]);
      expect(options?.map((option) => option.value), [6, 3, 12, 36]);
    });

    test('treats singular and plural as one unit', () {
      expect(
        rankableNumericOptions([
          '1 hora.',
          '2 horas.',
          '8 horas.',
          '18 horas.',
        ]),
        isNotNull,
      );
    });

    test('refuses mixed units, repeated values or a non-number', () {
      expect(
        rankableNumericOptions(['1 día', '1 mes', '2 meses', '3 meses']),
        isNull,
      );
      expect(
        rankableNumericOptions(['1 día', '1 día', '2 días', '3 días']),
        isNull,
      );
      expect(
        rankableNumericOptions(['1 día', '2 días', '3 días', 'Nunca']),
        isNull,
      );
    });
  });

  group('quantitiesIn', () {
    test('finds quantities with a unit and skips bare numbers', () {
      final quantities = quantitiesIn(
        'En 15 días, según el art. 22 de la Ley 16/1987, hasta 3,5 toneladas.',
      );
      expect(quantities.map((quantity) => quantity.label), [
        '15 días',
        '3,5 toneladas',
      ]);
    });

    test('labels one of a unit in the singular', () {
      expect(quantitiesIn('1 hora').single.label, '1 hora');
      expect(quantitiesIn('25 %').single.label, '25 %');
    });
  });
}
