import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

void main() {
  group('Affiliate', () {
    test('may only attribute, with no discount', () {
      const affiliate = Affiliate(code: 'PEPE', name: 'Autoescuela Pepe');

      expect(affiliate.discountPercent, isNull);
    });

    for (final percent in [0, 100]) {
      test('rejects a $percent % discount', () {
        expect(
          () => Affiliate(
            code: 'PEPE',
            name: 'Autoescuela Pepe',
            discountPercent: percent,
          ),
          throwsA(isA<AssertionError>()),
        );
      });
    }
  });
}
