import 'package:entitlement_repository/src/purchases/delivery_ledger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group(DeliveryLedger, () {
    late DeliveryLedger ledger;

    setUp(() => ledger = DeliveryLedger());

    test('accepts a sync with nothing delivered meanwhile', () {
      final ticket = ledger.startSync();

      expect(ledger.acceptSync(ticket), isEmpty);
    });

    test('names the products delivered while a sync waited', () {
      ledger.recordDelivery('before');
      final ticket = ledger.startSync();
      ledger.recordDelivery('premium');

      expect(ledger.acceptSync(ticket), {'premium'});
    });

    test('drops a sync once a later one was accepted', () {
      final first = ledger.startSync();
      final second = ledger.startSync();

      expect(ledger.acceptSync(second), isEmpty);
      expect(ledger.acceptSync(first), isNull);
    });

    test('accepts an earlier sync whose answer arrives first', () {
      final first = ledger.startSync();
      final second = ledger.startSync();

      expect(ledger.acceptSync(first), isEmpty);
      expect(ledger.acceptSync(second), isEmpty);
    });
  });
}
