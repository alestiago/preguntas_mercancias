import '../models/account_device.dart';
import '../models/account_session.dart';
import '../models/account_session_exception.dart';

/// The adapter owns the transport and translates failures to [AccountSessionException].
abstract interface class AccountSessionClient {
  /// Null only when there is no authenticated session.
  Future<AccountSession?> current();
  Future<OpenAccountSessionResult> open({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
  });
  Future<AccountSession> replace({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
    required String challenge,
  });
  Future<DeviceHistory> list();
  Future<void> revoke(String handle);
  Future<bool> recordActivity();
}
