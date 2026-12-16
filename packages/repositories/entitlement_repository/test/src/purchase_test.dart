import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';

void main() {
  // The ids are stored user data: a failure here means a rename lost data.
  test('store platform ids stay the same', () {
    expect(
      {for (final store in StorePlatform.values) store: store.id},
      {
        StorePlatform.appStore: 'app_store',
        StorePlatform.playStore: 'play_store',
        StorePlatform.web: 'web',
      },
    );
  });

  test('tryParse finds a known id, and nothing for an unknown one', () {
    expect(StorePlatform.tryParse('play_store'), StorePlatform.playStore);
    expect(StorePlatform.tryParse('microsoft_store'), isNull);
  });
}
