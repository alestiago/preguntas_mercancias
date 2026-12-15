import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../client/store_transaction.dart';
import '../models/purchase.dart';

/// Reconciles verified purchases for one store, without doing I/O.
final class PurchaseReconciler {
  const PurchaseReconciler(this.store, this.policy);

  final PurchaseStore store;
  final FeaturePolicy policy;

  bool recognizes(String productId) =>
      Entitlement.values.any((e) => e.id == productId);

  /// Keep one purchase per store and entitlement. A full snapshot removes
  /// refunded products. Never roll back a product delivered during its query.
  List<Purchase> reconcile(
    List<Purchase> current,
    List<PurchasedStoreTransaction> transactions, {
    required DateTime now,
    required bool snapshot,
    Set<String> protectedProducts = const {},
  }) {
    final existing = {
      for (final p in current)
        if (p.store == store) p.entitlement.id: p,
    };
    final merged = {
      for (final p in current)
        if (p.store != store ||
            !snapshot ||
            protectedProducts.contains(p.entitlement.id))
          (p.store, p.entitlement): p,
    };
    for (final transaction in transactions) {
      final id = transaction.productId;
      if (protectedProducts.contains(id)) continue;
      final entitlement = Entitlement.values
          .where((e) => e.id == id)
          .firstOrNull;
      if (entitlement == null) continue;
      final key = (store, entitlement);
      final previous = merged[key];
      final next = _purchaseFromTransaction(
        transaction,
        entitlement,
        previous ?? existing[id],
        now,
      );
      // A store may deliver a batch out of order or replay an older payment.
      if (previous != null && _older(next, previous)) continue;
      merged[key] = next;
    }
    return List.unmodifiable(merged.values);
  }

  Purchase _purchaseFromTransaction(
    PurchasedStoreTransaction transaction,
    Entitlement entitlement,
    Purchase? previous,
    DateTime now,
  ) {
    final identity = transaction.transactionId ?? transaction.orderId;
    final previousIdentity = previous?.transactionId ?? previous?.orderId;
    // Without a date or a distinct identity, treat a replay as the same
    // payment. Repeated restores must never extend its original deadline.
    final same =
        previous != null &&
        (identity == null ||
            previousIdentity == null ||
            identity == previousIdentity);
    final paid = transaction.purchasedAt;
    final keepDate = paid == null && same;
    final purchasedAt = paid ?? (keepDate ? previous.purchasedAt : null);
    return Purchase(
      entitlement: entitlement,
      store: store,
      purchasedAt: purchasedAt,
      orderId: transaction.orderId ?? (same ? previous.orderId : null),
      transactionId:
          transaction.transactionId ?? (same ? previous.transactionId : null),
      endsAt: keepDate && previous.endsAt != null
          ? previous.endsAt
          : policy.expirationFor(entitlement, purchasedAt ?? now),
    );
  }

  bool _older(Purchase candidate, Purchase previous) {
    if (candidate.purchasedAt != null && previous.purchasedAt != null) {
      return candidate.purchasedAt!.isBefore(previous.purchasedAt!);
    }
    final a = candidate.endsAt;
    final b = previous.endsAt;
    return a != null && b != null && a.isBefore(b);
  }
}
