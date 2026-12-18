import 'package:dart_kit/dart_kit.dart';

import 'client/account_session_client.dart';
import 'models/account_device.dart';
import 'models/account_session.dart';
import 'models/account_session_exception.dart';

/// One instance per authenticated UID. Dispose it on account changes.
/// A new instance resumes from the HttpOnly cookie through [current].
final class AccountSessionRepository {
  AccountSessionRepository({
    required this.userId,
    required this._client,
    required this._device,
    required Future<String> Function() loadDeviceKey,
    required this._getIdTokenFor,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _loadDeviceKey = cacheSuccessfulFuture(loadDeviceKey);

  final String userId;
  final AccountSessionClient _client;
  final DeviceInfo _device;
  final Future<String> Function() _loadDeviceKey;
  final Future<String?> Function(String userId) _getIdTokenFor;
  final DateTime Function() _now;
  final _session = WatchedValue<AccountSession?>(null);
  List<ReplacementChoice> _choices = const [];
  Future<void> _queue = Future.value();
  DateTime? _lastActivity;
  bool _closed = false;

  /// Last server-validated session, followed by changes. Call [current]
  /// on resume to detect remote revocation.
  Stream<AccountSession?> watchSession() => _session.watch().distinct();

  Future<AccountSession?> current() => _run(_resume);

  Future<AccountSession?> _resume() async {
    final session = await _client.current();
    if (session == null ||
        session.userId != userId ||
        !session.expiresAt.isAfter(_now())) {
      _clear();
      return null;
    }
    return _accept(session);
  }

  /// Prefer an existing matching cookie. A transport failure never triggers
  /// a second sign-in. Call only when a new sign-in is intended.
  Future<OpenAccountSessionResult> resumeOrOpen() => _run(() async {
    final existing = await _resume();
    if (existing != null) return existing;
    return _open();
  });

  Future<OpenAccountSessionResult> open() => _run(_open);

  Future<OpenAccountSessionResult> _open() async {
    final key = await _loadDeviceKey();
    final result = await _client.open(
      device: _device,
      deviceKey: key,
      token: await _token(),
    );
    switch (result) {
      case AccountSession():
        return _accept(result);
      case AccountSessionLimit(:final choices):
        _clear();
        _choices = choices;
        return result;
    }
  }

  Future<AccountSession> replace(ReplacementChoice choice) => _run(() async {
    if (!_choices.contains(choice)) {
      throw const AccountSessionException(AccountSessionFailure.stale);
    }
    final token = await _token();
    _choices = const [];
    return _accept(
      await _client.replace(
        token: token,
        device: _device,
        deviceKey: await _loadDeviceKey(),
        challenge: choice.challenge,
      ),
    );
  });

  Future<DeviceHistory> list() => _run(_list);

  Future<DeviceHistory> _list() async {
    final active = _active();
    final history = await _client.list();
    final current = history.devices.where((device) => device.isCurrent);
    if (current.length != 1 || current.single.handle != active.handle) {
      throw const AccountSessionException(
        AccountSessionFailure.unauthenticated,
      );
    }
    return history;
  }

  Future<void> revoke(String handle) => _run(() async {
    final active = _active();
    await _client.revoke(handle);
    if (handle == active.handle) _clear();
  });

  /// Uses the handles from a single snapshot. A newer sign-in on the
  /// same device cannot be revoked by a delayed request.
  Future<void> revokeOthers() => _run(() async {
    final history = await _list();
    for (final device in history.devices) {
      if (!device.isCurrent && device.handle != null) {
        try {
          await _client.revoke(device.handle!);
        } on AccountSessionException catch (error) {
          if (error.failure != AccountSessionFailure.stale) rethrow;
        }
      }
    }
  });

  Future<void> signOut() => _run(() async {
    final active = _session.value ?? await _resume();
    if (active == null) return;
    try {
      await _client.revoke(active.handle);
    } on AccountSessionException catch (error) {
      if (error.failure != AccountSessionFailure.unauthenticated &&
          error.failure != AccountSessionFailure.stale) {
        rethrow;
      }
    }
    _clear();
  });

  /// Report meaningful activity, at most once in five minutes per session.
  /// A failed call does not consume the retry window.
  Future<bool> recordActivity() => _run(() async {
    final active = _active();
    final last = _lastActivity;
    final now = _now();
    if (last != null &&
        !now.isBefore(last) &&
        now.difference(last) < const Duration(minutes: 5)) {
      return false;
    }
    // Another tab can have replaced the shared browser cookie.
    final cookie = await _client.current();
    if (cookie?.userId != userId || cookie?.handle != active.handle) {
      throw const AccountSessionException(
        AccountSessionFailure.unauthenticated,
      );
    }
    final updated = await _client.recordActivity();
    _lastActivity = now;
    return updated;
  });

  Future<String> _token() async {
    final token = await _getIdTokenFor(userId);
    if (_closed) {
      throw const AccountSessionException(AccountSessionFailure.closed);
    }
    if (token == null || token.isEmpty) {
      throw const AccountSessionException(
        AccountSessionFailure.unauthenticated,
      );
    }
    return token;
  }

  AccountSession _active() {
    final session = _session.value;
    if (session == null || !session.expiresAt.isAfter(_now())) {
      throw const AccountSessionException(
        AccountSessionFailure.unauthenticated,
      );
    }
    return session;
  }

  AccountSession _accept(AccountSession session) {
    if (session.userId != userId || !session.expiresAt.isAfter(_now())) {
      throw const AccountSessionException(
        AccountSessionFailure.unauthenticated,
      );
    }
    if (_closed) {
      throw const AccountSessionException(AccountSessionFailure.closed);
    }
    _choices = const [];
    if (_session.value?.handle != session.handle) _lastActivity = null;
    if (_session.value?.handle != session.handle ||
        _session.value?.expiresAt != session.expiresAt) {
      _session.value = session;
    }
    return session;
  }

  void _clear() {
    _choices = const [];
    _lastActivity = null;
    if (_session.value != null) _session.value = null;
  }

  // Serialize cookie rotations, replacement and sign-out, including retries.
  Future<T> _run<T>(Future<T> Function() operation) {
    final result = _queue.then((_) async {
      if (_closed) {
        throw const AccountSessionException(AccountSessionFailure.closed);
      }
      try {
        final value = await operation();
        if (_closed) {
          throw const AccountSessionException(AccountSessionFailure.closed);
        }
        return value;
      } on AccountSessionException catch (error) {
        if (error.failure == AccountSessionFailure.unauthenticated) _clear();
        rethrow;
      } on Object {
        throw const AccountSessionException(AccountSessionFailure.unavailable);
      }
    });
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Finish outstanding cookie writes before starting a different account.
  /// Closing the repository never signs the user out.
  Future<void> close() async {
    _closed = true;
    await _queue;
    _clear();
    await _session.close();
  }
}
