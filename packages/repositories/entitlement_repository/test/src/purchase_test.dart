import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

void main() {
  // The ids are stored user data: a failure here means a rename lost data.
  test('purchase store ids stay the same', () {
    expect(
      {for (final store in PurchaseStore.values) store: store.id},
      {
        PurchaseStore.appStore: 'app_store',
        PurchaseStore.playStore: 'play_store',
        PurchaseStore.web: 'web',
      },
    );
  });
}
