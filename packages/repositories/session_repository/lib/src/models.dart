enum DeviceKind { phone, tablet, laptop, desktop }

enum SessionStatus { active, closed, revoked, expired }

typedef DeviceInfo = ({String name, DeviceKind kind, String platform});

sealed class OpenSessionResult {
  const OpenSessionResult();
}

/// The handle identifies one sign-in. Only the server cookie grants access.
final class Session extends OpenSessionResult {
  const Session({
    required this.userId,
    required this.handle,
    required this.expiresAt,
  });
  final String userId;
  final String handle;
  final DateTime expiresAt;
}

final class SessionLimit extends OpenSessionResult {
  SessionLimit(Iterable<ReplacementChoice> choices)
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

final class SessionDevice {
  const SessionDevice({
    required this.info,
    required this.firstSeenAt,
    required this.lastActiveAt,
    required this.status,
    required this.isCurrent,
    this.handle,
  });
  final DeviceInfo info;
  final DateTime firstSeenAt;
  final DateTime lastActiveAt;
  final SessionStatus status;
  final bool isCurrent;
  final String? handle;
}

final class DeviceHistory {
  DeviceHistory({required this.limit, required Iterable<SessionDevice> devices})
    : devices = List.unmodifiable(devices);
  final int limit;
  final List<SessionDevice> devices;
}

enum SessionFailure {
  unauthenticated,
  stale,
  invalidDevice,
  unavailable,
  forbidden,
  invalidResponse,
  storage,
  closed,
}

final class SessionException implements Exception {
  const SessionException(this.failure);
  final SessionFailure failure;
  @override
  String toString() => 'SessionException($failure)';
}
