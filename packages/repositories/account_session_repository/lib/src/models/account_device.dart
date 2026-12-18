/// What the server shows for a device. Never a credential.
enum DeviceKind { phone, tablet, laptop, desktop }

typedef DeviceInfo = ({String name, DeviceKind kind, String platform});

enum AccountSessionStatus { active, closed, revoked, expired }

final class AccountDevice {
  const AccountDevice({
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
  final AccountSessionStatus status;
  final bool isCurrent;
  final String? handle;
}

final class DeviceHistory {
  DeviceHistory({required this.limit, required Iterable<AccountDevice> devices})
    : devices = List.unmodifiable(devices);
  final int limit;
  final List<AccountDevice> devices;
}
