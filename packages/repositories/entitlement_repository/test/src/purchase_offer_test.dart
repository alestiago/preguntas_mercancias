import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

const _regular = StorePrice(
  formatted: '9,99 €',
  amountMicros: 9990000,
  currencyCode: 'EUR',
);
const _discounted = StorePrice(
  formatted: '7,99 €',
  amountMicros: 7990000,
  currencyCode: 'EUR',
);

void main() {
  group('PurchaseOffer', () {
    test('is discounted when it has a regular price', () {
      final offer = PurchaseOffer(
        id: 'premium:pepe20',
        entitlement: Entitlement.premium,
        price: _discounted,
        regularPrice: _regular,
      );

      expect(offer.isDiscounted, isTrue);
    });

    test('is not discounted without a regular price', () {
      final offer = PurchaseOffer(
        id: 'premium',
        entitlement: Entitlement.premium,
        price: _regular,
      );

      expect(offer.isDiscounted, isFalse);
    });

    test('rejects a regular price that is not higher', () {
      expect(
        () => PurchaseOffer(
          id: 'premium',
          entitlement: Entitlement.premium,
          price: _regular,
          regularPrice: _discounted,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('rejects a regular price in another currency', () {
      expect(
        () => PurchaseOffer(
          id: 'premium',
          entitlement: Entitlement.premium,
          price: _discounted,
          regularPrice: const StorePrice(
            formatted: r'$10.99',
            amountMicros: 10990000,
            currencyCode: 'USD',
          ),
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
