import 'package:authentication_repository/authentication_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'authentication_errors.dart';

/// Adapts the initialized Firebase app to the repository's identity contract.
/// The app normally creates this through FirebaseAuthenticationProject.
final class FirebaseAuthenticationClient implements AuthenticationClient {
  FirebaseAuthenticationClient.start({
    required String emailLinkUrl,
    String? androidPackageName,
    String? iosBundleId,
    required this._auth,
    @visibleForTesting this._isWeb = kIsWeb,
    @visibleForTesting this._googleSignIn,
  }) : _settings = firebase.ActionCodeSettings(
         url: emailLinkUrl,
         handleCodeInApp: true,
         androidPackageName: androidPackageName,
         iOSBundleId: iosBundleId,
       );

  final firebase.FirebaseAuth _auth;
  final firebase.ActionCodeSettings _settings;
  final bool _isWeb;
  final GoogleSignIn? _googleSignIn;

  // The native plugin requires exactly one initialization per process.
  static final _nativeGoogle = GoogleSignIn.instance.initialize().then(
    (_) => GoogleSignIn.instance,
  );

  @override
  User? get currentUser {
    try {
      return _user(_auth.currentUser);
    } on Object catch (error) {
      throw authenticationException(error);
    }
  }

  @override
  Stream<User?> watchUser() {
    try {
      return _auth.userChanges().map(_user).handleError((Object error) {
        throw authenticationException(error);
      });
    } on Object catch (error) {
      return Stream.error(authenticationException(error));
    }
  }

  static User? _user(firebase.User? user) => user == null
      ? null
      : User(
          id: user.uid,
          isAnonymous: user.isAnonymous,
          email: user.email,
          name: user.displayName,
          photoUrl: user.photoURL,
        );

  @override
  Future<void> signInAnonymously() => withAuthenticationErrors(() async {
    await _auth.signInAnonymously();
  });

  @override
  Future<void> signInWithGoogle() => withAuthenticationErrors(() async {
    if (_isWeb) {
      await _auth.signInWithPopup(firebase.GoogleAuthProvider());
      return;
    }
    await _auth.signInWithCredential(await _googleCredential());
  });

  @override
  Future<void> linkWithGoogle() => withAuthenticationErrors(() async {
    final guest = _auth.currentUser;
    if (guest == null || !guest.isAnonymous) {
      throw const AuthenticationException(
        AuthenticationFailure.reauthenticationRequired,
      );
    }
    if (_isWeb) {
      await guest.linkWithPopup(firebase.GoogleAuthProvider());
    } else {
      final credential = await _googleCredential();
      if (_auth.currentUser?.uid != guest.uid) {
        throw const AuthenticationException(
          AuthenticationFailure.reauthenticationRequired,
        );
      }
      await guest.linkWithCredential(credential);
    }
  });

  Future<firebase.OAuthCredential> _googleCredential() async {
    final google = _googleSignIn ?? await _nativeGoogle;
    final account = await google.authenticate();
    final token = account.authentication.idToken;
    if (token == null || token.isEmpty) {
      throw const AuthenticationException(AuthenticationFailure.unavailable);
    }
    return firebase.GoogleAuthProvider.credential(idToken: token);
  }

  @override
  Future<void> sendSignInLink({required String email}) =>
      withAuthenticationErrors(
        () => _auth.sendSignInLinkToEmail(
          email: email,
          actionCodeSettings: _settings,
        ),
      );

  @override
  Future<void> signInWithEmailLink({
    required String email,
    required String link,
  }) => withAuthenticationErrors(() async {
    if (!_auth.isSignInWithEmailLink(link)) {
      throw const AuthenticationException(AuthenticationFailure.invalidLink);
    }
    await _auth.signInWithEmailLink(email: email, emailLink: link);
  });

  @override
  Future<String?> getIdToken() =>
      withAuthenticationErrors(() async => _auth.currentUser?.getIdToken());

  @override
  Future<void> signOut() => withAuthenticationErrors(() async {
    final googleAccount =
        !_isWeb &&
        (_auth.currentUser?.providerData.any(
              (provider) => provider.providerId == 'google.com',
            ) ??
            false);
    await _auth.signOut();
    if (googleAccount) {
      final google = _googleSignIn ?? await _nativeGoogle;
      await google.signOut();
    }
  });
}
