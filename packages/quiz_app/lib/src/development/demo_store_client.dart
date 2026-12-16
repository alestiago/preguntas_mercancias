import 'dart:async';

import 'package:entitlement_repository/entitlement_repository.dart';

/// A pretend store for debug builds, until the real ones sell Premium: it
/// sells every product it is asked about for [price], and charges nothing.
///
/// TODO(store-setup): stop using it once `premium` exists in App Store
/// Connect and the Play Console (PURCHASES_PLAN.md, Appendix A), so debug
/// builds buy from the stores' sandboxes instead, and delete it.
///
/// A purchase completes a moment after [startPurchase], dated then, as the stores'
/// sheets do. It never syncs: [fetchOwnedPurchases] fails as if offline, so the repository
/// keeps its local copy, where a demo purchase lasts like a real one. A real
/// store's first sync on [store] replaces it.
final class DemoStoreClient implements StoreClient {
  DemoStoreClient({
    required this.store,
    required this.price,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  @override
  final StorePlatform store;

  /// What every product costs. Never charged.
  final StorePrice price;

  final DateTime Function() _now;

  final _transactions = StreamController<StoreTransaction>.broadcast();
  var _orderCount = 0;

  @override
  Future<List<StoreProduct>> products(Set<String> productIds) async => [
    for (final id in productIds) StoreProduct(id: id, price: price),
  ];

  @override
  Future<void> startPurchase(String productId) async {
    _orderCount += 1;
    final orderId = 'DEMO-$_orderCount';
    // After startPurchase returns, as a store reports a purchase once its sheet closes.
    unawaited(
      Future<void>(() {
        _transactions.add(
          PurchasedStoreTransaction(
            productId: productId,
            purchasedAt: _now().toUtc(),
            orderId: orderId,
          ),
        );
      }),
    );
  }

  @override
  Stream<StoreTransaction> get transactions => _transactions.stream;

  @override
  Future<List<PurchasedStoreTransaction>> fetchOwnedPurchases() async =>
      throw const StoreClientException(
        StoreFailure.storeUnavailable,
        'The demo store never syncs.',
      );

  @override
  Future<void> finishTransaction(StoreTransaction transaction) async {}
}
