import 'dart:async';

import '../models/purchase.dart';

/// Calls `onEnd` when the next purchase ends, so access changes while the
/// app is open, without a use or a sync. It follows the purchases, and
/// starts over after each change.
final class PurchaseEndTimer {
  PurchaseEndTimer({
    required Stream<List<Purchase>> purchases,
    required this._now,
    required this._onEnd,
  }) {
    _subscription = purchases.listen(_schedule);
  }

  /// Browser timers have a signed 32-bit millisecond limit. A longer wait is
  /// made of several: `onEnd` re-reads the time, and nothing has ended yet.
  static const maxDelay = Duration(days: 24);

  final DateTime Function() _now;
  final void Function() _onEnd;
  late final StreamSubscription<List<Purchase>> _subscription;
  Timer? _timer;
  bool _closed = false;

  void _schedule(List<Purchase> purchases) {
    _timer?.cancel();
    if (_closed) return;
    final now = _now();
    final next = _nextEnd(purchases, after: now);
    if (next == null) return;
    final delay = next.difference(now);
    _timer = Timer(delay > maxDelay ? maxDelay : delay, _onEnd);
  }

  /// The soonest end of [purchases] after [after], or null when none ends.
  static DateTime? _nextEnd(
    List<Purchase> purchases, {
    required DateTime after,
  }) {
    DateTime? next;
    for (final Purchase(:endsAt) in purchases) {
      if (endsAt != null &&
          endsAt.isAfter(after) &&
          (next == null || endsAt.isBefore(next))) {
        next = endsAt;
      }
    }
    return next;
  }

  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    await _subscription.cancel();
  }
}
