import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:account_session_repository/account_session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const phone = (name: 'Phone', platform: 'Android', kind: DeviceKind.phone);
final now = DateTime.utc(2026, 1, 1);
final active = AccountSession(
  userId: 'user',
  handle: 'current',
  expiresAt: now.add(const Duration(hours: 1)),
);
final choice = ReplacementChoice(
  label: 'Old',
  lastActiveAt: now,
  challenge: 'secret',
);

void main() {
  late _Client client;
  late AccountSessionRepository repository;
  late DateTime clock;
  String? token;
  var tokenReads = 0;
  setUp(() {
    client = _Client();
    token = 'proof';
    tokenReads = 0;
    clock = now;
    repository = AccountSessionRepository(
      userId: 'user',
      client: client,
      device: phone,
      now: () => clock,
      loadDeviceKey: () async => 'stable-key',
      getIdTokenFor: (id) async {
        tokenReads++;
        expect(id, 'user');
        return token;
      },
    );
    addTearDown(repository.close);
  });

  test('device UUID persists per app, shares concurrent reads and repairs corruption', () async {
    SharedPreferences.setMockInitialValues({'app.session_device_key': 'bad'});
    final key = SharedPreferencesDeviceKey(keyPrefix: 'app');
    final keys = await Future.wait([key.load(), key.load()]);
    expect(
      keys.first,
      matches(
        RegExp(
          r'^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$',
        ),
      ),
    );
    expect(keys.last, keys.first);
    expect(
      await SharedPreferencesDeviceKey(keyPrefix: 'app').load(),
      keys.first,
    );
    expect(
      await SharedPreferencesDeviceKey(keyPrefix: 'other').load(),
      isNot(keys.first),
    );
  });

  test('concurrent resumes open once, subsequent calls reuse the cookie without tokens', () async {
    final events = expectLater(
      repository.watchSession(),
      emitsInOrder([null, active, null]),
    );
    final both = await Future.wait([
      repository.resumeOrOpen(),
      repository.resumeOrOpen(),
    ]);
    expect(both, [active, active]);
    expect(tokenReads, 1);
    expect(await repository.watchSession().first, active);
    await repository.signOut();
    expect(client.revoked, ['current']);
    await events;
  });

  test(
    'a different account cannot resume or request another user’s token',
    () async {
      client.session = AccountSession(
        userId: 'other',
        handle: 'foreign',
        expiresAt: active.expiresAt,
      );
      expect(await repository.current(), isNull);
      token = null;
      await expectLater(
        repository.resumeOrOpen(),
        fails(AccountSessionFailure.unauthenticated),
      );
      expect(client.tokens, isEmpty);
      expect(await repository.watchSession().first, isNull);
    },
  );

  test('a limit requires an explicit current choice and fresh proof on replacement', () async {
    client.limit = true;
    final limit = await repository.open() as AccountSessionLimit;
    expect(limit.choices.single, choice);
    expect(await repository.watchSession().first, isNull);
    final stale = ReplacementChoice(
      label: choice.label,
      lastActiveAt: now,
      challenge: 'other',
    );
    await expectLater(
      repository.replace(stale),
      fails(AccountSessionFailure.stale),
    );
    token = 'new proof';
    expect(await repository.replace(choice), active);
    expect(client.tokens, ['proof', 'new proof']);
    expect(client.keys, ['stable-key', 'stable-key']);
    await expectLater(
      repository.replace(choice),
      fails(AccountSessionFailure.stale),
    );
    expect(choice.toString(), isNot(contains('secret')));
  });

  test(
    'lists history but revokes only active siblings, then the current device',
    () async {
      await repository.open();
      expect((await repository.list()).devices.length, 3);
      await repository.revokeOthers();
      expect(client.revoked, ['sibling']);
      expect(await repository.watchSession().first, active);
      await repository.revoke('current');
      expect(await repository.watchSession().first, isNull);
      await expectLater(
        repository.list(),
        fails(AccountSessionFailure.unauthenticated),
      );
    },
  );

  test('throttles successful reports, retries failures and clears revoked sessions', () async {
    await repository.open();
    client.failure = AccountSessionFailure.unavailable;
    await expectLater(
      repository.recordActivity(),
      fails(AccountSessionFailure.unavailable),
    );
    client.failure = null;
    expect(
      await Future.wait([
        repository.recordActivity(),
        repository.recordActivity(),
      ]),
      [true, false],
    );
    clock = now.add(const Duration(minutes: 5));
    client.failure = AccountSessionFailure.unauthenticated;
    await expectLater(
      repository.recordActivity(),
      fails(AccountSessionFailure.unauthenticated),
    );
    expect(client.activityCalls, 3);
    expect(await repository.watchSession().first, isNull);
    expect(tokenReads, 1);
  });

  test(
    'a different browser cookie cannot receive this user’s activity',
    () async {
      await repository.open();
      client.session = AccountSession(
        userId: 'other',
        handle: 'foreign',
        expiresAt: active.expiresAt,
      );
      await expectLater(
        repository.recordActivity(),
        fails(AccountSessionFailure.unauthenticated),
      );
      expect(client.activityCalls, 0);
      expect(await repository.watchSession().first, isNull);
    },
  );

  test('expired sessions cannot record activity', () async {
    await repository.open();
    clock = active.expiresAt;
    await expectLater(
      repository.recordActivity(),
      fails(AccountSessionFailure.unauthenticated),
    );
    expect(client.activityCalls, 0);
  });

  test(
    'failed resume does not open another session or expose transport details',
    () async {
      client.broken = true;
      await expectLater(
        repository.resumeOrOpen(),
        fails(AccountSessionFailure.unavailable),
      );
      expect(tokenReads, 0);
    },
  );

  test('disposal does not sign out or accept a late response', () async {
    final gate = client.gate = Completer<AccountSession?>();
    final waiting = expectLater(
      repository.current(),
      fails(AccountSessionFailure.closed),
    );
    await Future<void>.delayed(Duration.zero);
    final closing = repository.close();
    gate.complete(active);
    await Future.wait([waiting, closing]);
    expect(client.revoked, isEmpty);
  });
}

Matcher fails(AccountSessionFailure failure) => throwsA(
  isA<AccountSessionException>().having((e) => e.failure, 'failure', failure),
);

final class _Client implements AccountSessionClient {
  AccountSession? session;
  Completer<AccountSession?>? gate;
  bool limit = false;
  bool broken = false;
  AccountSessionFailure? failure;
  int activityCalls = 0;
  final revoked = <String>[];
  final keys = <String>[];
  final tokens = <String>[];

  @override
  Future<AccountSession?> current() async {
    if (broken) throw StateError('sensitive');
    if (gate != null) return gate!.future;
    return session;
  }

  @override
  Future<OpenAccountSessionResult> open({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
  }) async {
    keys.add(deviceKey);
    tokens.add(token);
    if (limit) return AccountSessionLimit([choice]);
    return session = active;
  }

  @override
  Future<AccountSession> replace({
    required String token,
    required String deviceKey,
    required DeviceInfo device,
    required String challenge,
  }) async {
    expect(challenge, choice.challenge);
    keys.add(deviceKey);
    tokens.add(token);
    return session = active;
  }

  @override
  Future<DeviceHistory> list() async => DeviceHistory(
    limit: 2,
    devices: [
      for (final handle in ['current', 'sibling', null])
        AccountDevice(
          info: phone,
          firstSeenAt: now,
          lastActiveAt: now,
          status: handle == null
              ? AccountSessionStatus.closed
              : AccountSessionStatus.active,
          isCurrent: handle == 'current',
          handle: handle,
        ),
    ],
  );

  @override
  Future<void> revoke(String handle) async {
    revoked.add(handle);
  }

  @override
  Future<bool> recordActivity() async {
    activityCalls++;
    if (failure != null) throw AccountSessionException(failure!);
    return true;
  }
}
