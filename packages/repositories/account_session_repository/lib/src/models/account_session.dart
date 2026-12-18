sealed class OpenAccountSessionResult {
  const OpenAccountSessionResult();
}

/// One sign-in of an account on one installation or browser profile, as the
/// server admitted it. Not a practice session. The handle identifies the
/// sign-in; only the server cookie grants access.
final class AccountSession extends OpenAccountSessionResult {
  const AccountSession({
    required this.userId,
    required this.handle,
    required this.expiresAt,
  });
  final String userId;
  final String handle;
  final DateTime expiresAt;
}

final class AccountSessionLimit extends OpenAccountSessionResult {
  AccountSessionLimit(Iterable<ReplacementChoice> choices)
    : choices = List.unmodifiable(choices);
  final List<ReplacementChoice> choices;
}

/// Keep the challenge in memory and out of logs. Pass the original choice
/// back to the repository after the user explicitly selects a device.
final class ReplacementChoice {
  const ReplacementChoice({
    required this.label,
    required this.lastActiveAt,
    required this.challenge,
  });
  final String label;
  final DateTime lastActiveAt;
  final String challenge;
}
