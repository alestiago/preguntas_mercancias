/// Reasons a caller can act on without depending on an identity provider.
enum AuthenticationFailure {
  cancelled,
  invalidEmail,
  invalidLink,
  expiredLink,
  tooManyRequests,
  reauthenticationRequired,
  accountAlreadyLinked,
  unavailable,
  unknown,
}

/// A failed authentication operation. Contains no credentials or provider data.
final class AuthenticationException implements Exception {
  const AuthenticationException(this.failure);

  final AuthenticationFailure failure;

  @override
  String toString() => 'AuthenticationException($failure)';
}
