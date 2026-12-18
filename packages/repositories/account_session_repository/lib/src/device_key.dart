import 'package:dart_kit/dart_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'models/account_session_exception.dart';

/// Share one loader across accounts in this installation. Never persist a
/// session credential, replacement challenge or Firebase token here.
final class SharedPreferencesDeviceKey {
  SharedPreferencesDeviceKey({required String keyPrefix})
    : _key = '$keyPrefix.session_device_key';

  final String _key;
  late final Future<String> Function() load = cacheSuccessfulFuture(_load);

  static final _valid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  Future<String> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final value = preferences.get(_key);
      if (value is String && _valid.hasMatch(value)) return value;
      final key = const Uuid().v4();
      if (await preferences.setString(_key, key)) return key;
    } on Object {
      // Storage errors may include the value or the underlying platform.
    }
    throw const AccountSessionException(AccountSessionFailure.storage);
  }
}
