import 'models.dart';

/// The adapter owns the transport and translates failures to [SessionException].
abstract interface class SessionClient {
  /// Null only when there is no authenticated session.
  Future<Session?> current();
  Future<OpenSessionResult> open({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
  });
  Future<Session> replace({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
    required String challenge,
  });
  Future<DeviceHistory> list();
  Future<void> revoke(String handle);
  Future<bool> recordActivity();
}
