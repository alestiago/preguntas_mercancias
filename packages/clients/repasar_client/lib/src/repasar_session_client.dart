import 'package:authentication_repository/authentication_repository.dart';
import 'package:connectrpc/connect.dart' as rpc;
import 'package:repasar_api_client/repasar_api_client.dart' as api;
import 'package:session_repository/session_repository.dart';

final class RepasarSessionClient
    implements SessionClient, AccountDeletionClient {
  RepasarSessionClient(rpc.Transport transport)
    : _sessions = api.SessionsServiceClient(transport),
      _accounts = api.AccountsServiceClient(transport);

  final api.SessionsServiceClient _sessions;
  final api.AccountsServiceClient _accounts;

  @override
  Future<Session?> current() async {
    try {
      return await _call(
        () async =>
            _session((await _sessions.current(api.CurrentRequest())).session),
      );
    } on SessionException catch (error) {
      if (error.failure == SessionFailure.unauthenticated) return null;
      rethrow;
    }
  }

  @override
  Future<OpenSessionResult> open({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
  }) => _call(() async {
    final result = await _sessions.open(
      api.OpenRequest(device: _device(deviceKey, device)),
      headers: _credentials(token),
    );
    switch (result.whichResult()) {
      case api.OpenResponse_Result.session:
        return _session(result.session);
      case api.OpenResponse_Result.limit:
        if (result.limit.choices.isEmpty) throw _invalid;
        return SessionLimit(
          result.limit.choices.map((choice) {
            if (choice.challenge.isEmpty || choice.label.isEmpty) {
              throw _invalid;
            }
            return ReplacementChoice(
              label: choice.label,
              challenge: choice.challenge,
              lastActiveAt: _time(choice.lastActiveAtMs.toInt()),
            );
          }),
        );
      case api.OpenResponse_Result.notSet:
        throw _invalid;
    }
  });

  @override
  Future<Session> replace({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
    required String challenge,
  }) => _call(() async {
    final result = await _sessions.replace(
      api.ReplaceRequest(
        device: _device(deviceKey, device),
        challenge: challenge,
      ),
      headers: _credentials(token),
    );
    return _session(result.session);
  });

  @override
  Future<DeviceHistory> list() => _call(() async {
    final history = await _sessions.list(api.ListRequest());
    if (history.limit < 1) throw _invalid;
    return DeviceHistory(
      limit: history.limit,
      devices: history.devices.map((item) {
        final status = switch (item.status) {
          api.SessionStatus.SESSION_STATUS_ACTIVE => SessionStatus.active,
          api.SessionStatus.SESSION_STATUS_CLOSED => SessionStatus.closed,
          api.SessionStatus.SESSION_STATUS_EXPIRED => SessionStatus.expired,
          api.SessionStatus.SESSION_STATUS_REVOKED => SessionStatus.revoked,
          _ => throw _invalid,
        };
        if ((status == SessionStatus.active) != item.handle.isNotEmpty ||
            (item.current && status != SessionStatus.active) ||
            item.firstSeenAtMs > item.lastActiveAtMs) {
          throw _invalid;
        }
        return SessionDevice(
          info: (
            name: item.name,
            platform: item.platform,
            kind: _kinds.entries
                .firstWhere(
                  (entry) => entry.value == item.kind,
                  orElse: () => throw _invalid,
                )
                .key,
          ),
          status: status,
          isCurrent: item.current,
          handle: item.handle.isEmpty ? null : item.handle,
          firstSeenAt: _time(item.firstSeenAtMs.toInt()),
          lastActiveAt: _time(item.lastActiveAtMs.toInt()),
        );
      }),
    );
  });

  @override
  Future<void> revoke(String handle) => _call(() async {
    await _sessions.revoke(api.RevokeRequest(handle: handle));
  });

  @override
  Future<bool> recordActivity() => _call(
    () async =>
        (await _sessions.recordActivity(api.RecordActivityRequest())).updated,
  );

  @override
  Future<void> deleteAccount({
    required String token,
    required bool confirm,
  }) async {
    try {
      await _accounts.deleteAccount(
        api.DeleteAccountRequest(confirm: confirm),
        headers: _credentials(token),
      );
    } on rpc.ConnectException catch (error) {
      throw AuthenticationException(
        error.code == rpc.Code.unauthenticated
            ? AuthenticationFailure.reauthenticationRequired
            : AuthenticationFailure.unavailable,
      );
    } on Object {
      throw const AuthenticationException(AuthenticationFailure.unavailable);
    }
  }

  static const _kinds = {
    DeviceKind.phone: api.DeviceKind.DEVICE_KIND_PHONE,
    DeviceKind.tablet: api.DeviceKind.DEVICE_KIND_TABLET,
    DeviceKind.laptop: api.DeviceKind.DEVICE_KIND_LAPTOP,
    DeviceKind.desktop: api.DeviceKind.DEVICE_KIND_DESKTOP,
  };
  static const _invalid = SessionException(SessionFailure.invalidResponse);

  static api.Device _device(String key, DeviceInfo info) => api.Device(
    key: key,
    name: info.name,
    platform: info.platform,
    kind: _kinds[info.kind],
  );

  static Session _session(api.Session session) {
    if (session.uid.isEmpty || session.handle.isEmpty) throw _invalid;
    return Session(
      userId: session.uid,
      handle: session.handle,
      expiresAt: _time(session.expiresAtMs.toInt()),
    );
  }

  static DateTime _time(int milliseconds) {
    if (milliseconds <= 0 || milliseconds > 8640000000000000) throw _invalid;
    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }

  static rpc.Headers _credentials(String token) =>
      rpc.Headers()..add('authorization', 'Bearer $token');

  static Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on SessionException {
      rethrow;
    } on rpc.ConnectException catch (error) {
      throw SessionException(switch (error.code) {
        rpc.Code.unauthenticated => SessionFailure.unauthenticated,
        rpc.Code.permissionDenied => SessionFailure.forbidden,
        rpc.Code.failedPrecondition ||
        rpc.Code.notFound => SessionFailure.stale,
        rpc.Code.invalidArgument => SessionFailure.invalidDevice,
        _ => SessionFailure.unavailable,
      });
    } on Object {
      throw const SessionException(SessionFailure.unavailable);
    }
  }
}
