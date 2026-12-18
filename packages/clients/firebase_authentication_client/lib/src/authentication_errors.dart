import 'package:authentication_repository/authentication_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:google_sign_in/google_sign_in.dart';

/// Discard SDK messages and credentials at the adapter boundary.
AuthenticationException authenticationException(Object error) {
  if (error is AuthenticationException) return error;
  final failure = switch (error) {
    firebase.FirebaseAuthException(:final code) => switch (code) {
      'popup-closed-by-user' ||
      'cancelled-popup-request' ||
      'web-context-cancelled' => AuthenticationFailure.cancelled,
      'credential-already-in-use' ||
      'email-already-in-use' ||
      'account-exists-with-different-credential' =>
        AuthenticationFailure.accountAlreadyLinked,
      'requires-recent-login' => AuthenticationFailure.reauthenticationRequired,
      'invalid-email' => AuthenticationFailure.invalidEmail,
      'invalid-action-code' ||
      'invalid-email-link' => AuthenticationFailure.invalidLink,
      'expired-action-code' => AuthenticationFailure.expiredLink,
      'too-many-requests' => AuthenticationFailure.tooManyRequests,
      'network-request-failed' ||
      'popup-blocked' ||
      'operation-not-allowed' ||
      'auth-domain-config-required' ||
      'unauthorized-domain' => AuthenticationFailure.unavailable,
      _ => AuthenticationFailure.unknown,
    },
    GoogleSignInException(code: GoogleSignInExceptionCode.canceled) =>
      AuthenticationFailure.cancelled,
    GoogleSignInException() ||
    firebase.FirebaseException() => AuthenticationFailure.unavailable,
    _ => AuthenticationFailure.unknown,
  };
  return AuthenticationException(failure);
}

Future<T> withAuthenticationErrors<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (error) {
    throw authenticationException(error);
  }
}
