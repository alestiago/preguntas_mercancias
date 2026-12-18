enum AccountSessionFailure {
  unauthenticated,
  stale,
  invalidDevice,
  unavailable,
  forbidden,
  invalidResponse,
  storage,
  closed,
}

final class AccountSessionException implements Exception {
  const AccountSessionException(this.failure);
  final AccountSessionFailure failure;
  @override
  String toString() => 'AccountSessionException($failure)';
}
