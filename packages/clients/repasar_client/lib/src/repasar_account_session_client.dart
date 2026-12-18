import 'package:account_session_repository/account_session_repository.dart';
import 'package:connectrpc/connect.dart' as rpc;
import 'package:repasar_api_client/repasar_api_client.dart' as api;

import 'connect.dart';

/// [AccountSessionClient] over the Sessions service.
///
/// Sessions belong to one product, the app's [bankId]: each product has its
/// own device limit, and a session for another product is rejected.
final class RepasarAccountSessionClient implements AccountSessionClient {
  RepasarAccountSessionClient(rpc.Transport transport, {required this.bankId})
    : _sessions = api.SessionsServiceClient(transport) {
    if (bankId.isEmpty) throw ArgumentError('A bank is required.');
  }

  /// The product whose sessions this client opens.
  final String bankId;

  final api.SessionsServiceClient _sessions;

  @override
  Future<AccountSession?> current() async {
    try {
      return await _call(
        () async =>
            _session((await _sessions.current(api.CurrentRequest())).session),
      );
    } on AccountSessionException catch (error) {
      if (error.failure == AccountSessionFailure.unauthenticated) return null;
      rethrow;
    }
  }

  @override
  Future<OpenAccountSessionResult> open({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
  }) => _call(() async {
    final result = await _sessions.open(
      api.OpenRequest(device: _device(deviceKey, device), bankId: bankId),
      headers: bearer(token),
    );
    switch (result.whichResult()) {
      case api.OpenResponse_Result.session:
        return _session(result.session);
      case api.OpenResponse_Result.limit:
        if (result.limit.choices.isEmpty) throw _invalid;
        return AccountSessionLimit(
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
  Future<AccountSession> replace({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
    required String challenge,
  }) => _call(() async {
    final result = await _sessions.replace(
      api.ReplaceRequest(
        device: _device(deviceKey, device),
        challenge: challenge,
        bankId: bankId,
      ),
      headers: bearer(token),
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
          api.SessionStatus.SESSION_STATUS_ACTIVE =>
            AccountSessionStatus.active,
          api.SessionStatus.SESSION_STATUS_CLOSED =>
            AccountSessionStatus.closed,
          api.SessionStatus.SESSION_STATUS_EXPIRED =>
            AccountSessionStatus.expired,
          api.SessionStatus.SESSION_STATUS_REVOKED =>
            AccountSessionStatus.revoked,
          _ => throw _invalid,
        };
        if ((status == AccountSessionStatus.active) != item.handle.isNotEmpty ||
            (item.current && status != AccountSessionStatus.active) ||
            item.firstSeenAtMs > item.lastActiveAtMs) {
          throw _invalid;
        }
        return AccountDevice(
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

  static const _kinds = {
    DeviceKind.phone: api.DeviceKind.DEVICE_KIND_PHONE,
    DeviceKind.tablet: api.DeviceKind.DEVICE_KIND_TABLET,
    DeviceKind.laptop: api.DeviceKind.DEVICE_KIND_LAPTOP,
    DeviceKind.desktop: api.DeviceKind.DEVICE_KIND_DESKTOP,
  };
  static const _invalid = AccountSessionException(
    AccountSessionFailure.invalidResponse,
  );

  static api.Device _device(String key, DeviceInfo info) => api.Device(
    key: key,
    name: info.name,
    platform: info.platform,
    kind: _kinds[info.kind],
  );

  AccountSession _session(api.Session session) {
    if (session.uid.isEmpty ||
        session.handle.isEmpty ||
        session.bankId != bankId) {
      throw _invalid;
    }
    return AccountSession(
      userId: session.uid,
      handle: session.handle,
      expiresAt: _time(session.expiresAtMs.toInt()),
    );
  }

  static DateTime _time(int milliseconds) {
    if (milliseconds <= 0 || milliseconds > 8640000000000000) throw _invalid;
    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }

  static Future<T> _call<T>(Future<T> Function() call) =>
      translateErrors<T, AccountSessionException>(
        call,
        (code) => AccountSessionException(switch (code) {
          rpc.Code.unauthenticated => AccountSessionFailure.unauthenticated,
          rpc.Code.permissionDenied => AccountSessionFailure.forbidden,
          rpc.Code.failedPrecondition ||
          rpc.Code.notFound => AccountSessionFailure.stale,
          rpc.Code.invalidArgument => AccountSessionFailure.invalidDevice,
          _ => AccountSessionFailure.unavailable,
        }),
      );
}
