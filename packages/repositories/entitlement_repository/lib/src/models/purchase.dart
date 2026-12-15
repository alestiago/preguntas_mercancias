import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

/// Where a purchase was paid.
///
/// [id] is stored user data (the local copy of the purchases keeps it).
/// Never change it after a release.
enum PurchaseStore {
  appStore('app_store'),
  playStore('play_store'),
  web('web');

  const PurchaseStore(this.id);

  final String id;
}

/// Something the user bought.
///
/// It gives its [entitlement] until [endsAt]; once that has passed it stays
/// in the local copy, so the user can see when it ended, but owns nothing.
final class Purchase extends Equatable {
  const Purchase({
    required this.entitlement,
    required this.store,
    this.purchasedAt,
    this.orderId,
    this.transactionId,
    this.endsAt,
  });

  final Entitlement entitlement;

  final PurchaseStore store;

  /// When it was paid, when the store says.
  final DateTime? purchasedAt;

  /// The store's order number, such as Google Play's "GPA.…", when the store
  /// gives one. Shown on the receipt, for the user to quote to the store.
  final String? orderId;

  /// A store transaction id distinct from the receipt's order number, if any.
  final String? transactionId;

  /// When it stops giving its [entitlement], or null when it never does: the
  /// day it was paid plus how long the app's policy says the entitlement
  /// lasts (`FeaturePolicy.durations`).
  final DateTime? endsAt;

  /// Whether it gives its [entitlement] at [at].
  bool isActiveAt(DateTime at) => switch (endsAt) {
    final endsAt? => at.isBefore(endsAt),
    null => true,
  };

  @override
  List<Object?> get props => [
    entitlement,
    store,
    purchasedAt,
    orderId,
    transactionId,
    endsAt,
  ];
}
