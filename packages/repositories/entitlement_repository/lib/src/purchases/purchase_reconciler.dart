import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../client/store_transaction.dart';
import '../models/purchase.dart';

/// Merges what one [store] reports into the purchases, without doing I/O.
///
/// The purchases keep one per store and entitlement. Purchases from other
/// stores are never touched.
final class PurchaseReconciler {
  const PurchaseReconciler(this.store, this.policy);

  final StorePlatform store;

  /// Says how long each entitlement lasts (`FeaturePolicy.endsAtFor`).
  final FeaturePolicy policy;

  /// Whether [productId] is an entitlement's product. The store may report
  /// others, which the app doesn't sell.
  bool recognizes(String productId) => Entitlement.tryParse(productId) != null;

  /// [current] with the purchase the store delivered in [transaction]. An
  /// older payment than the one kept, replayed by the store, changes nothing.
  List<Purchase> applyDelivery(
    List<Purchase> current,
    PurchasedStoreTransaction transaction, {
    required DateTime now,
  }) => _merge(current, [transaction], now: now, keepOwn: (_) => true);

  /// [current] with this store's purchases replaced by [owned], what the
  /// store says the account owns now, so a refunded purchase goes away.
  ///
  /// The products in [delivered] were delivered while the store answered:
  /// the answer may predate them, so their purchases stay as they are.
  List<Purchase> applySync(
    List<Purchase> current,
    List<PurchasedStoreTransaction> owned, {
    required DateTime now,
    Set<String> delivered = const {},
  }) => _merge(
    current,
    [
      for (final transaction in owned)
        if (!delivered.contains(transaction.productId)) transaction,
    ],
    now: now,
    keepOwn: (purchase) => delivered.contains(purchase.entitlement.id),
  );

  /// [current], keeping other stores' purchases and those of this store that
  /// [keepOwn] accepts, with [transactions] merged in.
  List<Purchase> _merge(
    List<Purchase> current,
    List<PurchasedStoreTransaction> transactions, {
    required DateTime now,
    required bool Function(Purchase purchase) keepOwn,
  }) {
    final saved = {
      for (final purchase in current)
        if (purchase.store == store) purchase.entitlement: purchase,
    };
    final merged = {
      for (final purchase in current)
        if (purchase.store != store || keepOwn(purchase))
          (purchase.store, purchase.entitlement): purchase,
    };
    for (final transaction in transactions) {
      final entitlement = Entitlement.tryParse(transaction.productId);
      if (entitlement == null) continue;
      final key = (store, entitlement);
      final kept = merged[key];
      final next = _purchaseOf(
        transaction,
        entitlement,
        previous: kept ?? saved[entitlement],
        now: now,
      );
      // A store may deliver a batch out of order or replay an older payment.
      if (kept != null && _isOlder(next, than: kept)) continue;
      merged[key] = next;
    }
    return List.unmodifiable(merged.values);
  }

  /// The purchase [transaction] reports, given the [previous] one of the same
  /// entitlement, if any.
  Purchase _purchaseOf(
    PurchasedStoreTransaction transaction,
    Entitlement entitlement, {
    required Purchase? previous,
    required DateTime now,
  }) {
    final samePayment =
        previous != null && _isSamePayment(transaction, previous);
    // An undated replay of a payment already kept keeps its date and its end:
    // repeated restores must never extend the original deadline.
    final undatedReplay = samePayment && transaction.purchasedAt == null;
    final purchasedAt =
        transaction.purchasedAt ??
        (undatedReplay ? previous.purchasedAt : null);
    return Purchase(
      entitlement: entitlement,
      store: store,
      purchasedAt: purchasedAt,
      orderId: transaction.orderId ?? (samePayment ? previous.orderId : null),
      transactionId:
          transaction.transactionId ??
          (samePayment ? previous.transactionId : null),
      endsAt:
          transaction.expiresAt ??
          (undatedReplay ? previous.endsAt : null) ??
          policy.endsAtFor(entitlement, purchasedAt ?? now),
    );
  }

  /// Whether [transaction] reports the payment [previous] keeps. Without an
  /// identity on either side, a replay is taken as the same payment.
  static bool _isSamePayment(
    PurchasedStoreTransaction transaction,
    Purchase previous,
  ) {
    final identity = transaction.identity;
    final previousIdentity = previous.identity;
    return identity == null ||
        previousIdentity == null ||
        identity == previousIdentity;
  }

  /// Whether [candidate] was paid before [than], by date or else by end.
  static bool _isOlder(Purchase candidate, {required Purchase than}) {
    if ((candidate.purchasedAt, than.purchasedAt) case (
      final paid?,
      final keptPaid?,
    )) {
      return paid.isBefore(keptPaid);
    }
    if ((candidate.endsAt, than.endsAt) case (final ends?, final keptEnds?)) {
      return ends.isBefore(keptEnds);
    }
    return false;
  }
}
