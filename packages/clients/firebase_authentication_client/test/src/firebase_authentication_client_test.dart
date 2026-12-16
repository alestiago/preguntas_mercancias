import 'dart:async';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:firebase_authentication_client/firebase_authentication_client.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

const _url = 'https://auth.example.org/finish';
const _email = 'Ana@example.org';
const _link = 'https://example.org/sign-in?mode=signIn&oobCode=abc%2Bdef';

void main() {
  late _Auth auth;
  late _Google google;
  late AuthenticationClient client;

  FirebaseAuthenticationClient start({bool web = true}) =>
      FirebaseAuthenticationClient.start(
        auth: auth,
        emailLinkUrl: _url,
        isWeb: web,
        googleSignIn: google,
      );

  setUp(() {
    auth = _Auth();
    google = _Google();
    client = start();
    addTearDown(auth.changes.close);
  });

  group(FirebaseAuthenticationProject, () {
    test('an unconfigured build does not initialize Firebase', () async {
      expect(
        await const FirebaseAuthenticationProject.none().startClient(),
        isNull,
      );
    });

    FirebaseAuthenticationProject project({
      String url = _url,
      String id = 'project',
      String key = 'example',
    }) => FirebaseAuthenticationProject(
      options: FirebaseOptions(
        apiKey: key,
        appId: 'app',
        messagingSenderId: 'sender',
        projectId: id,
        authDomain: 'auth.example.org',
        iosBundleId: 'org.example.ios',
      ),
      emailLinkUrl: url,
      androidPackageName: 'org.example.app',
    );

    test('passes project and email settings to the appropriate SDK', () async {
      final configured = await project().startClient(
        initialize: (options) async {
          expect(options.projectId, 'project');
          expect(options.apiKey, 'example');
          expect(options.appId, 'app');
          expect(options.authDomain, 'auth.example.org');
          expect(options.messagingSenderId, 'sender');
          return auth;
        },
      );
      await configured!.sendSignInLink(email: _email);
      expect(auth.settings?.androidPackageName, 'org.example.app');
      expect(auth.settings?.iOSBundleId, 'org.example.ios');
      expect(auth.emulator, isNull);
    });

    test(
      'demo projects connect to loopback before exposing the client',
      () async {
        final local = project(
          id: 'demo-repasar-dev',
          url: 'http://localhost:5111/',
        );
        final client = await local.startClient(initialize: (_) async => auth);
        expect(client, isA<AuthenticationClient>());
        expect(auth.emulator, ('127.0.0.1', 9099));
      },
    );

    test('demo keys cannot initialize a cloud project', () async {
      var initialized = false;
      await expectLater(
        project(key: 'demo-placeholder').startClient(
          initialize: (_) async {
            initialized = true;
            return auth;
          },
        ),
        _failsWith(AuthenticationFailure.unavailable),
      );
      expect(initialized, isFalse);
    });

    test('rejects invalid continuation URLs before initialization', () {
      expect(() => project(url: 'not-a-url'), throwsArgumentError);
      expect(() => project(url: 'http://example.org'), throwsArgumentError);
      expect(() => project(url: 'http://localhost:5111'), throwsArgumentError);
      expect(
        () => project(id: 'demo-local', url: 'http://example.org'),
        throwsArgumentError,
      );
    });

    test('initialization errors stay behind the client boundary', () async {
      await expectLater(
        project().startClient(
          initialize: (_) async => throw StateError('private'),
        ),
        _failsWith(AuthenticationFailure.unknown),
      );
    });
  });

  test(
    'maps anonymous identities and follows upgrades with the same ID',
    () async {
      await client.signInAnonymously();
      expect(client.currentUser?.isAnonymous, isTrue);
      final events = expectLater(
        client.watchUser().map((user) => user?.isAnonymous),
        emitsInOrder([true, false]),
      );
      auth.changes.add(_User());
      await events;
      expect(google.calls, isEmpty);
    },
  );

  test('translates a disabled anonymous provider', () async {
    auth.error = firebase.FirebaseAuthException(code: 'operation-not-allowed');
    await expectLater(
      client.signInAnonymously(),
      _failsWith(AuthenticationFailure.unavailable),
    );
  });

  test('maps restored identity, profile updates and sign-out', () async {
    expect(client.currentUser, isNull);
    auth.currentUser = _User();
    const user = User(id: 'one', email: _email, name: 'Ana', photoUrl: 'photo');
    expect(client.currentUser, user);
    final events = expectLater(
      client.watchUser(),
      emitsInOrder([
        user,
        const User(id: 'one', email: _email, name: 'Ana B', photoUrl: 'photo'),
        null,
      ]),
    );
    auth.changes.add(_User(name: 'Ana B'));
    auth.changes.add(null);
    await events;
    expect(await client.watchUser().first, user);
  });

  test(
    'stream errors are translated and subsequent events still arrive',
    () async {
      final events = expectLater(
        client.watchUser(),
        emitsInOrder([
          null,
          emitsError(_failure(AuthenticationFailure.unavailable)),
          isA<User>(),
        ]),
      );
      auth.changes.addError(
        firebase.FirebaseAuthException(code: 'network-request-failed'),
      );
      auth.changes.add(_User());
      await events;
    },
  );

  test(
    'web uses a Firebase Google popup and signs out through Firebase',
    () async {
      await client.signInWithGoogle();
      expect(auth.popup, isA<firebase.GoogleAuthProvider>());
      expect(google.calls, isEmpty);
      await client.signOut();
      expect(auth.signedOut, isTrue);
      expect(google.calls, isEmpty);
    },
  );

  test(
    'native exchanges a Google ID token and signs out of both SDKs',
    () async {
      final native = start(web: false);
      await native.signInWithGoogle();
      expect(auth.popup, isNull);
      expect(
        (auth.credential as firebase.OAuthCredential).idToken,
        'google-token',
      );
      auth.currentUser = _User();
      await native.signOut();
      expect(auth.signedOut, isTrue);
      expect(google.calls, ['authenticate', 'signOut']);
    },
  );

  test('Google cancellation stops before the Firebase exchange', () async {
    google.cancelled = true;
    await expectLater(
      start(web: false).signInWithGoogle(),
      _failsWith(AuthenticationFailure.cancelled),
    );
    expect(auth.credential, isNull);
  });

  test('a missing Google token cannot be exchanged', () async {
    google.token = null;
    await expectLater(
      start(web: false).signInWithGoogle(),
      _failsWith(AuthenticationFailure.unavailable),
    );
    expect(auth.credential, isNull);
  });

  test(
    'sends an in-app link to a fixed URL and redeems the original link',
    () async {
      final repository = AuthenticationRepository(client: client);
      await repository.sendSignInLink(email: ' $_email ');
      expect(auth.email, _email);
      expect(auth.settings?.handleCodeInApp, isTrue);
      expect(auth.settings?.url, _url);
      expect(repository.currentUser, isNull);
      await repository.signInWithEmailLink(email: _email, link: _link);
      expect(auth.redeemed, (_email, _link));
    },
  );

  test('rejects other kinds of email actions before redemption', () async {
    await expectLater(
      client.signInWithEmailLink(email: _email, link: 'reset-password'),
      _failsWith(AuthenticationFailure.invalidLink),
    );
    expect(auth.redeemed, isNull);
  });

  test('reads ID tokens from the current Firebase user on demand', () async {
    expect(await client.getIdToken(), isNull);
    auth.currentUser = _User();
    expect(await client.getIdToken(), 'firebase-1');
    expect(await client.getIdToken(), 'firebase-2');
  });

  for (final entry in {
    'popup-closed-by-user': AuthenticationFailure.cancelled,
    'popup-blocked': AuthenticationFailure.unavailable,
    'invalid-email': AuthenticationFailure.invalidEmail,
    'invalid-action-code': AuthenticationFailure.invalidLink,
    'expired-action-code': AuthenticationFailure.expiredLink,
    'too-many-requests': AuthenticationFailure.tooManyRequests,
    'other': AuthenticationFailure.unknown,
  }.entries) {
    test('maps ${entry.key} without forwarding provider data', () async {
      auth.error = firebase.FirebaseAuthException(
        code: entry.key,
        message: _link,
        email: _email,
      );
      await expectLater(client.signInWithGoogle(), _failsWith(entry.value));
    });
  }
}

Matcher _failure(AuthenticationFailure reason) => isA<AuthenticationException>()
    .having((error) => error.failure, 'reason', reason)
    .having((error) => error.toString(), 'diagnostics', isNot(contains(_email)))
    .having((error) => error.toString(), 'diagnostics', isNot(contains(_link)));

Matcher _failsWith(AuthenticationFailure reason) => throwsA(_failure(reason));

final class _Auth extends Fake implements firebase.FirebaseAuth {
  (String, int)? emulator;

  @override
  Future<void> useAuthEmulator(
    String host,
    int port, {
    bool automaticHostMapping = true,
  }) async {
    emulator = (host, port);
  }

  @override
  firebase.User? currentUser;
  final changes = StreamController<firebase.User?>.broadcast();
  firebase.AuthProvider? popup;
  firebase.AuthCredential? credential;
  firebase.ActionCodeSettings? settings;
  String? email;
  (String, String)? redeemed;
  bool signedOut = false;
  Object? error;

  @override
  Stream<firebase.User?> userChanges() => Stream.multi((listener) {
    listener.add(currentUser);
    final subscription = changes.stream.listen(
      listener.add,
      onError: listener.addError,
    );
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<firebase.UserCredential> signInAnonymously() async {
    if (error case final failure?) throw failure;
    currentUser = _User(isAnonymous: true);
    changes.add(currentUser);
    return _Credential();
  }

  @override
  Future<firebase.UserCredential> signInWithPopup(
    firebase.AuthProvider provider,
  ) async {
    if (error case final failure?) throw failure;
    popup = provider;
    return _Credential();
  }

  @override
  Future<firebase.UserCredential> signInWithCredential(
    firebase.AuthCredential credential,
  ) async {
    this.credential = credential;
    return _Credential();
  }

  @override
  Future<void> sendSignInLinkToEmail({
    required String email,
    required firebase.ActionCodeSettings actionCodeSettings,
  }) async {
    this.email = email;
    settings = actionCodeSettings;
  }

  @override
  bool isSignInWithEmailLink(String emailLink) => emailLink == _link;

  @override
  Future<firebase.UserCredential> signInWithEmailLink({
    required String email,
    required String emailLink,
  }) async {
    redeemed = (email, emailLink);
    return _Credential();
  }

  @override
  Future<void> signOut() async => signedOut = true;
}

final class _Credential extends Fake implements firebase.UserCredential {}

final class _User extends Fake implements firebase.User {
  _User({String name = 'Ana', this.isAnonymous = false}) : displayName = name;

  @override
  final bool isAnonymous;

  @override
  final String displayName;
  @override
  String get uid => 'one';
  @override
  String get email => _email;
  @override
  String get photoURL => 'photo';
  @override
  List<firebase.UserInfo> get providerData => [_Provider()];

  int _reads = 0;
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async =>
      'firebase-${++_reads}';
}

final class _Provider extends Fake implements firebase.UserInfo {
  @override
  String get providerId => 'google.com';
}

final class _Google extends Fake implements GoogleSignIn {
  final calls = <String>[];
  bool cancelled = false;
  String? token = 'google-token';

  @override
  Future<GoogleSignInAccount> authenticate({
    List<String> scopeHint = const [],
  }) async {
    calls.add('authenticate');
    if (cancelled) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      );
    }
    return _Account(token);
  }

  @override
  Future<void> signOut() async => calls.add('signOut');
}

final class _Account extends Fake implements GoogleSignInAccount {
  _Account(this._token);
  final String? _token;

  @override
  GoogleSignInAuthentication get authentication =>
      GoogleSignInAuthentication(idToken: _token);
}
