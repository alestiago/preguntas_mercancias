import 'package:bloc/bloc.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:equatable/equatable.dart';

import '../../shared/state/stream_watching.dart';

/// What Ajustes says about the user's Premium, from what they bought: how
/// long is left of the purchase that runs longest, or when the last one
/// ended (ADR 0012).
///
/// It reads the purchases, not the access: the developer override changes
/// what the app unlocks, not what the user paid for.
final class PremiumStatusCubit extends Cubit<PremiumStatus>
    with StreamWatching {
  PremiumStatusCubit({
    required this.entitlementRepository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const NoPremium()) {
    listenTo(
      entitlementRepository.watchPurchases(),
      onData: (purchases) => emit(_statusOf(purchases)),
      // A copy that can't be read shows no Premium, as the access does.
      onError: (_) {},
    );
  }

  final EntitlementRepository entitlementRepository;
  final DateTime Function() _now;

  PremiumStatus _statusOf(List<Purchase> purchases) {
    final now = _now();
    final running = [
      for (final purchase in purchases)
        if (purchase.isActiveAt(now)) purchase,
    ];
    if (running.isNotEmpty) {
      final ends = [for (final purchase in running) purchase.endsAt];
      if (ends.contains(null)) {
        return const ActivePremium();
      }
      final endsAt = _latest(ends.nonNulls);
      return ActivePremium(
        endsAt: endsAt,
        daysLeft: endsAt.difference(now).inDays,
      );
    }
    final ended = [for (final purchase in purchases) ?purchase.endsAt];
    if (ended.isEmpty) {
      return const NoPremium();
    }
    return EndedPremium(endedAt: _latest(ended));
  }

  static DateTime _latest(Iterable<DateTime> dates) =>
      dates.reduce((latest, date) => date.isAfter(latest) ? date : latest);
}

/// What the user has of Premium.
sealed class PremiumStatus extends Equatable {
  const PremiumStatus();
}

/// Never bought, or not in this copy yet: Ajustes says nothing.
final class NoPremium extends PremiumStatus {
  const NoPremium();

  @override
  List<Object?> get props => [];
}

/// Bought, and running.
final class ActivePremium extends PremiumStatus {
  const ActivePremium({this.endsAt, this.daysLeft})
    : assert(
        (endsAt == null) == (daysLeft == null),
        'Days are left only of a Premium that ends.',
      );

  /// When it ends, or null when it never does.
  final DateTime? endsAt;

  /// Whole days until [endsAt]: 0 on its last day.
  final int? daysLeft;

  @override
  List<Object?> get props => [endsAt, daysLeft];
}

/// Bought, and over.
final class EndedPremium extends PremiumStatus {
  const EndedPremium({required this.endedAt});

  final DateTime endedAt;

  @override
  List<Object?> get props => [endedAt];
}
