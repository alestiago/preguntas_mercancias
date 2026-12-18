import 'dart:async';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:test/test.dart';

const _user = User(id: 'one', email: 'Ana@example.org');
const _other = User(id: 'two');
const _link = 'https://example.org/sign-in?code=ab%2Bcd&next=%2F';

void main() {
  late _Client client;
  late AuthenticationRepository repository;

  setUp(() {
    client = _Client();
    repository = AuthenticationRepository(client: client);
    addTearDown(client.identity.close);
  });

  test(
    'each listener receives the current identity and subsequent changes',
    () async {
      final first = expectLater(
        repository.watchUser(),
        emitsInOrder([null, _user, _other, null]),
      );
      await repository.signInWithGoogle();
      expect(repository.currentUser, _user);
      final second = expectLater(
        repository.watchUser(),
        emitsInOrder([_user, _other, null]),
      );
      client.identity.value = _other;
      await repository.signOut();
      expect(repository.currentUser, isNull);
      await Future.wait([first, second]);
    },
  );

  test(
    'guest sign-in preserves existing sessions and observes upgrades',
    () async {
      const guest = User(id: 'one', isAnonymous: true);
      const upgraded = User(id: 'one');
      final events = expectLater(
        repository.watchUser(),
        emitsInOrder([null, guest, upgraded]),
      );
      await repository.signInAnonymously();
      expect(repository.currentUser, guest);
      await repository.signInAnonymously();
      client.identity.value = upgraded;
      await repository.signInAnonymously();
      expect(client.guestRequests, 1);
      expect(repository.currentUser, upgraded);
      await events;
    },
  );

  test('skips repeated identities but keeps profile updates', () async {
    client.identity.value = _user;
    const updated = User(id: 'one', email: 'Ana@example.org', name: 'Ana');
    final events = expectLater(
      repository.watchUser(),
      emitsInOrder([_user, updated]),
    );
    client.identity.value = User(id: 'one', email: 'Ana@example.org');
    client.identity.value = updated;
    await events;
  });

  test('a provider error is visible without inventing a sign-out', () async {
    client.identity.value = _user;
    const error = AuthenticationException(AuthenticationFailure.unavailable);
    final events = expectLater(
      repository.watchUser(),
      emitsInOrder([_user, emitsError(same(error)), _other]),
    );
    client.identity.addError(error);
    expect(repository.currentUser, _user);
    client.identity.value = _other;
    await events;
  });

  test('a cancelled Google sign-in leaves the current user alone', () async {
    client.identity.value = _other;
    client.cancelGoogle = true;
    await expectLater(
      repository.signInWithGoogle(),
      _failsWith(AuthenticationFailure.cancelled),
    );
    expect(repository.currentUser, _other);
  });

  test('linking upgrades the current guest and preserves their UID', () async {
    await repository.signInAnonymously();
    await repository.linkWithGoogle();
    expect(repository.currentUser, _user);
    await expectLater(
      repository.linkWithGoogle(),
      _failsWith(AuthenticationFailure.reauthenticationRequired),
    );
  });

  test('sending a link trims the email without signing in', () async {
    await repository.sendSignInLink(email: ' Ana@example.org ');
    expect(client.sentTo, _user.email);
    expect(repository.currentUser, isNull);
  });

  test('completing sign-in preserves email case and the exact link', () async {
    await repository.signInWithEmailLink(
      email: ' Ana@example.org ',
      link: _link,
    );
    expect(client.completedWith, (_user.email, _link));
    expect(repository.currentUser, _user);
  });

  test('rejects blank email addresses before either provider call', () async {
    await expectLater(
      repository.sendSignInLink(email: '  '),
      _failsWith(AuthenticationFailure.invalidEmail),
    );
    await expectLater(
      repository.signInWithEmailLink(email: '', link: _link),
      _failsWith(AuthenticationFailure.invalidEmail),
    );
    expect(client.sentTo, isNull);
    expect(client.completedWith, isNull);
  });

  test(
    'rejects an empty sign-in link before contacting the provider',
    () async {
      await expectLater(
        repository.signInWithEmailLink(email: 'Ana@example.org', link: '  '),
        _failsWith(AuthenticationFailure.invalidLink),
      );
      expect(client.completedWith, isNull);
    },
  );

  test('never requests a token when signed out', () async {
    expect(await repository.getIdToken(), isNull);
    expect(client.tokenReads, 0);
  });

  test('reads a fresh token from the client on every request', () async {
    client.identity.value = _user;
    expect(await repository.getIdToken(), 'token-1');
    expect(await repository.getIdToken(), 'token-2');
  });

  test('discards a pending token on sign-out or account switch', () async {
    for (final next in [null, _other]) {
      client.identity.value = _user;
      final refresh = Completer<String>();
      client.refresh = refresh.future;
      final token = repository.getIdToken();
      client.identity.value = next;
      refresh.complete('previous-token');
      expect(await token, isNull);
    }
  });

  test(
    'a different account cannot obtain proof or confirm a deletion',
    () async {
      client.identity.value = _user;
      final deletion = _Deletion();
      repository = AuthenticationRepository(
        client: client,
        accountDeletionClient: deletion,
      );
      expect(await repository.getIdTokenFor(_other.id), isNull);
      await expectLater(
        repository.deleteAccount(userId: _other.id, confirm: true),
        _failsWith(AuthenticationFailure.reauthenticationRequired),
      );
      await expectLater(
        repository.deleteAccount(userId: _user.id, confirm: false),
        _failsWith(AuthenticationFailure.cancelled),
      );
      expect(client.tokenReads, 0);
      expect(deletion.proof, isNull);
      expect(repository.currentUser, _user);
    },
  );

  test(
    'deletes only after proof and signs out the original identity',
    () async {
      client.identity.value = _user;
      final deletion = _Deletion();
      repository = AuthenticationRepository(
        client: client,
        accountDeletionClient: deletion,
      );
      await repository.deleteAccount(userId: _user.id, confirm: true);
      expect(deletion.proof, 'token-1');
      expect(repository.currentUser, isNull);
    },
  );

  test('a new identity survives a delayed deletion response', () async {
    client.identity.value = _user;
    final deletion = _Deletion()
      ..onDelete = () {
        client.identity.value = _other;
      };
    repository = AuthenticationRepository(
      client: client,
      accountDeletionClient: deletion,
    );
    await repository.deleteAccount(userId: _user.id, confirm: true);
    expect(repository.currentUser, _other);
  });

  test('user diagnostics do not include profile data', () {
    expect(_user.toString(), isNot(contains(_user.id)));
    expect(_user.toString(), isNot(contains(_user.email!)));
  });
}

Matcher _failsWith(AuthenticationFailure failure) => throwsA(
  isA<AuthenticationException>().having(
    (error) => error.failure,
    'failure',
    failure,
  ),
);

final class _Client implements AuthenticationClient {
  final identity = WatchedValue<User?>(null);
  bool cancelGoogle = false;
  int guestRequests = 0;
  String? sentTo;
  (String, String)? completedWith;
  int tokenReads = 0;
  Future<String>? refresh;

  @override
  User? get currentUser => identity.value;

  @override
  Stream<User?> watchUser() => identity.watch();

  @override
  Future<void> signInAnonymously() async {
    guestRequests++;
    identity.value = const User(id: 'one', isAnonymous: true);
  }

  @override
  Future<void> signInWithGoogle() async {
    if (cancelGoogle) {
      throw const AuthenticationException(AuthenticationFailure.cancelled);
    }
    identity.value = _user;
  }

  @override
  Future<void> linkWithGoogle() async => identity.value = _user;

  @override
  Future<void> sendSignInLink({required String email}) async {
    sentTo = email;
  }

  @override
  Future<void> signInWithEmailLink({
    required String email,
    required String link,
  }) async {
    completedWith = (email, link);
    identity.value = _user;
  }

  @override
  Future<String?> getIdToken() async {
    tokenReads++;
    return refresh ?? Future.value('token-$tokenReads');
  }

  @override
  Future<void> signOut() async {
    identity.value = null;
  }
}

final class _Deletion implements AccountDeletionClient {
  String? proof;
  void Function()? onDelete;
  @override
  Future<void> deleteAccount({
    required String token,
    required bool confirm,
  }) async {
    expect(confirm, isTrue);
    proof = token;
    onDelete?.call();
  }
}
