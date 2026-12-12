import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:purchase_repository/purchase_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group('StorePurchaseRepository', () {
    late List<String> events;
    late _FakePurchaseClient client;
    late _MemoryPurchaseStorage storage;
    late List<Affiliate> affiliates;
    late Object? affiliatesError;

    StorePurchaseRepository createRepository({bool withClient = true}) {
      final repository = StorePurchaseRepository(
        storage: storage,
        loadAffiliates: () async {
          if (affiliatesError case final error?) {
            throw error;
          }
          return affiliates;
        },
        client: withClient ? client : null,
      );
      addTearDown(repository.close);
      return repository;
    }

    setUp(() {
      events = [];
      client = _FakePurchaseClient(events);
      storage = _MemoryPurchaseStorage(events);
      affiliates = [pepe];
      affiliatesError = null;
    });

    group('local copy', () {
      test('answers from it before the store does', () async {
        storage.purchases = [playPurchase];
        client.ownedGate = Completer();
        final repository = createRepository();

        expect(await repository.current(), {Entitlement.premium});
        expect(await repository.watchPurchases().first, [playPurchase]);
      });

      test('owns nothing when it cannot be read', () async {
        storage.loadError = StateError('broken');
        client.ownedGate = Completer();
        final repository = createRepository();

        expect(await repository.current(), isEmpty);
      });
    });

    group('start-up sync', () {
      test("replaces the store's purchases with what it owns", () async {
        storage.purchases = [playPurchase, webPurchase];
        client.ownedTransactions = [];
        final repository = createRepository();
        await pumpEventQueue();

        // Refunded on Google Play: gone. Bought on the web: kept.
        expect(await repository.watchPurchases().first, [webPurchase]);
        expect(storage.purchases, [webPurchase]);
      });

      test('adds and finishes what the store owns', () async {
        client.ownedTransactions = [unfinishedPremium];
        final repository = createRepository();
        await pumpEventQueue();

        expect(await repository.current(), {Entitlement.premium});
        expect(storage.purchases, [playPurchase]);
        expect(events, ['save', 'finish premium']);
      });

      test('keeps the local copy when the store cannot be reached', () async {
        storage.purchases = [playPurchase];
        client.ownedError = const PurchaseStoreUnavailableException();
        final repository = createRepository();
        await pumpEventQueue();

        expect(await repository.current(), {Entitlement.premium});
        expect(storage.purchases, [playPurchase]);
      });

      test('keeps a purchase delivered while it waits for the store', () async {
        client.ownedGate = Completer();
        final repository = createRepository();
        await pumpEventQueue();

        client.deliver(unfinishedPremium);
        await pumpEventQueue();
        // The store answered before the purchase was paid.
        client.ownedGate!.complete();
        await pumpEventQueue();

        expect(await repository.current(), {Entitlement.premium});
      });
    });

    group('offerFor', () {
      test("is the store's price", () async {
        final repository = createRepository();

        final offer = await repository.offerFor(Entitlement.premium);

        expect(offer?.id, 'premium');
        expect(offer?.price, premiumPrice);
        expect(offer?.affiliate, isNull);
        expect(client.queriedProductIds, [
          {'premium'},
        ]);
      });

      test('carries the applied affiliate', () async {
        final repository = createRepository();
        await repository.applyAffiliateCode('pepe20');

        final offer = await repository.offerFor(Entitlement.premium);

        expect(offer?.affiliate, pepe);
        expect(offer?.isDiscounted, isFalse);
      });

      test('is null when the store does not sell it', () async {
        client.catalog = [];
        final repository = createRepository();

        expect(await repository.offerFor(Entitlement.premium), isNull);
      });

      test('is null without a store', () async {
        final repository = createRepository(withClient: false);

        expect(await repository.offerFor(Entitlement.premium), isNull);
      });

      test('throws when the store cannot be reached', () async {
        client.productsError = const PurchaseStoreUnavailableException();
        final repository = createRepository();

        await expectLater(
          repository.offerFor(Entitlement.premium),
          throwsA(isA<PurchaseStoreUnavailableException>()),
        );
      });
    });

    group('buy', () {
      late StorePurchaseRepository repository;
      late PurchaseOffer offer;

      setUp(() async {
        repository = createRepository();
        offer = (await repository.offerFor(Entitlement.premium))!;
        await pumpEventQueue();
        events.clear();
      });

      test('saves, then finishes, a completed purchase', () async {
        client.onBuy = (productId) => client.deliver(unfinishedPremium);

        final outcome = await repository.buy(offer);

        expect(outcome, CompletedPurchaseOutcome(playPurchase));
        expect(storage.purchases, [playPurchase]);
        expect(events, ['buy premium', 'save', 'finish premium']);
        expect(await repository.current(), {Entitlement.premium});
      });

      test('tells watchers', () async {
        final watched = repository.watchPurchases().take(2).toList();
        client.onBuy = (productId) => client.deliver(unfinishedPremium);

        await repository.buy(offer);

        expect(await watched, [
          <Purchase>[],
          [playPurchase],
        ]);
      });

      test('still completes, unfinished, when it cannot be saved', () async {
        storage.saveError = StateError('disk full');
        client.onBuy = (productId) => client.deliver(unfinishedPremium);

        final outcome = await repository.buy(offer);

        expect(outcome, CompletedPurchaseOutcome(playPurchase));
        expect(await repository.current(), {Entitlement.premium});
        // Not finished, so the store delivers it again on the next launch.
        expect(events, ['buy premium', 'save']);
      });

      test('is cancelled when Google Play reports it without a product', () {
        client.onBuy = (productId) => client.deliver(
          const StoreTransaction(
            productId: '',
            status: StoreTransactionStatus.cancelled,
          ),
        );

        expect(
          repository.buy(offer),
          completion(const CancelledPurchaseOutcome()),
        );
      });

      test('is pending, then owned once paid', () async {
        client.onBuy = (productId) => client.deliver(
          const StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.pending,
          ),
        );

        expect(await repository.buy(offer), const PendingPurchaseOutcome());
        expect(await repository.current(), isEmpty);

        client.deliver(unfinishedPremium);
        await pumpEventQueue();

        expect(await repository.current(), {Entitlement.premium});
        expect(events, contains('finish premium'));
      });

      test('fails with the reason the store gives', () async {
        client.buyError = const PurchaseClientException(
          StoreFailure.paymentNotAllowed,
        );

        expect(
          await repository.buy(offer),
          const FailedPurchaseOutcome(PurchaseFailureReason.paymentNotAllowed),
        );
      });

      test('fails when the store reports a failure', () async {
        client.onBuy = (productId) => client.deliver(
          const StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.failed,
            failure: StoreFailure.storeUnavailable,
          ),
        );

        expect(
          await repository.buy(offer),
          const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
        );
      });

      test('completes when the account already owns it', () async {
        client.buyError = const PurchaseClientException(
          StoreFailure.alreadyOwned,
        );
        client.ownedTransactions = [unfinishedPremium];

        expect(
          await repository.buy(offer),
          CompletedPurchaseOutcome(playPurchase),
        );
        expect(await repository.current(), {Entitlement.premium});
      });

      test('never finishes nor delivers an unverified purchase', () async {
        client.onBuy = (productId) => client.deliver(
          const StoreTransaction(
            productId: 'premium',
            status: StoreTransactionStatus.failed,
            failure: StoreFailure.unverified,
            needsFinishing: true,
          ),
        );

        expect(
          await repository.buy(offer),
          const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
        );
        expect(events, ['buy premium']);
        expect(await repository.current(), isEmpty);
      });

      test('answers a second call with the same outcome', () async {
        final first = repository.buy(offer);
        final second = repository.buy(offer);
        client.deliver(unfinishedPremium);

        expect(await first, CompletedPurchaseOutcome(playPurchase));
        expect(await second, CompletedPurchaseOutcome(playPurchase));
        expect(client.boughtProductIds, ['premium']);
      });

      test('fails without a store', () async {
        final withoutStore = createRepository(withClient: false);

        expect(
          await withoutStore.buy(offer),
          const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
        );
      });
    });

    group('transactions outside buy', () {
      test(
        'delivers a purchase left unfinished in an earlier session',
        () async {
          final repository = createRepository();
          await pumpEventQueue();
          events.clear();

          client.deliver(unfinishedPremium);
          await pumpEventQueue();

          expect(await repository.current(), {Entitlement.premium});
          expect(events, ['save', 'finish premium']);
        },
      );

      test(
        'finishes, without delivering, a product it does not know',
        () async {
          final repository = createRepository();
          await pumpEventQueue();
          events.clear();

          client.deliver(
            const StoreTransaction(
              productId: 'old_product',
              status: StoreTransactionStatus.purchased,
              needsFinishing: true,
            ),
          );
          await pumpEventQueue();

          expect(await repository.current(), isEmpty);
          expect(events, ['finish old_product']);
        },
      );
    });

    group('restore', () {
      test('returns what the store owns', () async {
        final repository = createRepository();
        await pumpEventQueue();
        client.ownedTransactions = [unfinishedPremium];

        expect(await repository.restore(), {Entitlement.premium});
        expect(storage.purchases, [playPurchase]);
      });

      test(
        'throws and changes nothing when the store cannot be reached',
        () async {
          storage.purchases = [playPurchase];
          client.ownedTransactions = [unfinishedPremium];
          final repository = createRepository();
          await pumpEventQueue();
          client.ownedError = const PurchaseStoreUnavailableException();

          await expectLater(
            repository.restore(),
            throwsA(isA<PurchaseStoreUnavailableException>()),
          );
          expect(await repository.current(), {Entitlement.premium});
        },
      );

      test('returns the local copy without a store', () async {
        storage.purchases = [webPurchase];
        final repository = createRepository(withClient: false);

        expect(await repository.restore(), {Entitlement.premium});
      });
    });

    group('affiliate codes', () {
      test('applies a known code, ignoring case and spaces', () async {
        final repository = createRepository();

        expect(
          await repository.applyAffiliateCode('  pepe20 '),
          const ValidAffiliateCodeCheck(pepe),
        );
        expect(await repository.watchAffiliate().first, pepe);
        expect(storage.affiliate, pepe);
      });

      test('changes nothing for an unknown code', () async {
        final repository = createRepository();

        expect(
          await repository.applyAffiliateCode('NOPE'),
          const UnknownAffiliateCodeCheck(),
        );
        expect(await repository.watchAffiliate().first, isNull);
      });

      test('changes nothing when the codes cannot be loaded', () async {
        affiliatesError = StateError('offline');
        final repository = createRepository();

        expect(
          await repository.applyAffiliateCode('PEPE20'),
          const UnavailableAffiliateCodeCheck(),
        );
        expect(storage.affiliate, isNull);
      });

      test('changes nothing when the code cannot be saved', () async {
        storage.saveError = StateError('disk full');
        final repository = createRepository();

        expect(
          await repository.applyAffiliateCode('PEPE20'),
          const UnavailableAffiliateCodeCheck(),
        );
        expect(await repository.watchAffiliate().first, isNull);
      });

      test('starts with the saved affiliate', () async {
        storage.affiliate = pepe;
        final repository = createRepository();

        expect(await repository.watchAffiliate().first, pepe);
      });

      test('removes the applied code', () async {
        storage.affiliate = pepe;
        final repository = createRepository();
        final watched = repository.watchAffiliate().take(2).toList();

        await repository.removeAffiliateCode();

        expect(await watched, [pepe, null]);
        expect(storage.affiliate, isNull);
      });
    });

    test('close ends a purchase still waiting for the store', () async {
      final repository = StorePurchaseRepository(
        storage: storage,
        loadAffiliates: () async => affiliates,
        client: client,
      );
      final offer = (await repository.offerFor(Entitlement.premium))!;
      final outcome = repository.buy(offer);

      await repository.close();

      expect(
        await outcome,
        const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
      );
    });
  });
}

const premiumPrice = StorePrice(
  formatted: '9,99 €',
  amountMicros: 9990000,
  currencyCode: 'EUR',
);

const pepe = Affiliate(
  code: 'PEPE20',
  name: 'Autoescuela Pepe',
  discountPercent: 20,
);

final paidAt = DateTime.utc(2026, 12, 12, 17, 42);

final unfinishedPremium = StoreTransaction(
  productId: 'premium',
  status: StoreTransactionStatus.purchased,
  purchasedAt: paidAt,
  orderId: 'GPA.3301-2345-6789-01234',
  needsFinishing: true,
);

final playPurchase = Purchase(
  entitlement: Entitlement.premium,
  store: PurchaseStore.playStore,
  purchasedAt: paidAt,
  orderId: 'GPA.3301-2345-6789-01234',
);

final webPurchase = Purchase(
  entitlement: Entitlement.premium,
  store: PurchaseStore.web,
  purchasedAt: DateTime.utc(2026, 11, 2),
);

/// A store in memory. Transactions are delivered by the test with [deliver],
/// optionally from [onBuy].
final class _FakePurchaseClient implements PurchaseClient {
  _FakePurchaseClient(this._events);

  final List<String> _events;
  final _transactions = StreamController<StoreTransaction>();

  @override
  PurchaseStore get store => PurchaseStore.playStore;

  List<StoreProduct> catalog = [
    const StoreProduct(id: 'premium', price: premiumPrice),
  ];
  Object? productsError;
  List<StoreTransaction> ownedTransactions = [];
  Object? ownedError;

  /// When set, [owned] waits for it.
  Completer<void>? ownedGate;
  Object? buyError;
  void Function(String productId)? onBuy;

  final List<Set<String>> queriedProductIds = [];
  final List<String> boughtProductIds = [];

  void deliver(StoreTransaction transaction) => _transactions.add(transaction);

  @override
  Future<List<StoreProduct>> products(Set<String> productIds) async {
    queriedProductIds.add(productIds);
    if (productsError case final error?) {
      throw error;
    }
    return [
      for (final product in catalog)
        if (productIds.contains(product.id)) product,
    ];
  }

  @override
  Future<void> buy(String productId) async {
    boughtProductIds.add(productId);
    _events.add('buy $productId');
    if (buyError case final error?) {
      throw error;
    }
    onBuy?.call(productId);
  }

  @override
  Stream<StoreTransaction> get transactions => _transactions.stream;

  @override
  Future<List<StoreTransaction>> owned() async {
    await ownedGate?.future;
    if (ownedError case final error?) {
      throw error;
    }
    return ownedTransactions;
  }

  @override
  Future<void> finish(StoreTransaction transaction) async {
    _events.add('finish ${transaction.productId}');
  }
}

final class _MemoryPurchaseStorage implements PurchaseStorage {
  _MemoryPurchaseStorage(this._events);

  final List<String> _events;
  List<Purchase> purchases = [];
  Affiliate? affiliate;
  Object? loadError;
  Object? saveError;

  @override
  Future<List<Purchase>> loadPurchases() async {
    if (loadError case final error?) {
      throw error;
    }
    return purchases;
  }

  @override
  Future<void> savePurchases(List<Purchase> purchases) async {
    _events.add('save');
    if (saveError case final error?) {
      throw error;
    }
    this.purchases = purchases;
  }

  @override
  Future<Affiliate?> loadAffiliate() async => affiliate;

  @override
  Future<void> saveAffiliate(Affiliate? affiliate) async {
    if (saveError case final error?) {
      throw error;
    }
    this.affiliate = affiliate;
  }
}
