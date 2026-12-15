import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  group('StoreEntitlementRepository', () {
    late List<String> events;
    late _FakePurchaseClient client;
    late _MemoryEntitlementStorage storage;
    late List<Affiliate> affiliates;
    late Object? affiliatesError;
    final now = DateTime.utc(2026, 12, 12, 10);

    StoreEntitlementRepository createRepository({
      bool withClient = true,
      FeaturePolicy policy = FeaturePolicy.unrestricted,
      bool allowsOverride = false,
      DateTime Function()? clock,
    }) {
      final repository = StoreEntitlementRepository(
        storage: storage,
        policy: policy,
        allowsOverride: allowsOverride,
        now: clock ?? () => now,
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
      storage = _MemoryEntitlementStorage(events);
      affiliates = [pepe];
      affiliatesError = null;
    });

    group('local copy', () {
      test('answers from it before the store does', () async {
        storage.purchases = [playPurchase];
        client.ownedGate = Completer();
        final repository = createRepository();

        expect(await ownedBy(repository), {Entitlement.premium});
        expect(await repository.watchPurchases().first, [playPurchase]);
      });

      test('owns nothing when it cannot be read', () async {
        storage.loadError = StateError('broken');
        client.ownedGate = Completer();
        final repository = createRepository();

        expect(await ownedBy(repository), isEmpty);
      });
    });

    group('access', () {
      const officialExamLimit = FeaturePolicy(
        free: {Feature.officialExam: UsageLimitFeatureRule(3)},
        grants: {
          Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
        },
      );
      const premiumUnlock = [
        FeatureUnlock(
          entitlement: Entitlement.premium,
          rule: UnlimitedFeatureRule(),
        ),
      ];

      setUp(() => client.ownedGate = Completer());

      test("follows the app's policy", () async {
        final repository = createRepository(policy: officialExamLimit);

        final access = await repository.watchAccess().first;

        expect(access.policy, officialExamLimit);
        expect(
          access.decide(Feature.officialExam),
          const AllowedFeatureDecision(
            remaining: 3,
            limit: 3,
            unlocks: premiumUnlock,
          ),
        );
      });

      test('allows everything without a policy, and records nothing', () async {
        final repository = createRepository();

        expect(
          await repository.use(Feature.officialExam),
          const AllowedFeatureDecision(),
        );
        expect(storage.featureUses, isEmpty);
      });

      test('use counts down, saves each use, then denies', () async {
        final repository = createRepository(policy: officialExamLimit);

        final decisions = [
          for (var i = 0; i < 4; i++)
            await repository.use(Feature.officialExam),
        ];

        expect(decisions.map((decision) => decision.runtimeType), [
          AllowedFeatureDecision,
          AllowedFeatureDecision,
          AllowedFeatureDecision,
          DeniedFeatureDecision,
        ]);
        expect(
          [
            for (final decision in decisions.take(3))
              (decision as AllowedFeatureDecision).remaining,
          ],
          [3, 2, 1],
        );
        expect(storage.featureUses[Feature.officialExam], [now, now, now]);
      });

      test('two uses at once take the last one once', () async {
        storage.featureUses = {
          Feature.officialExam: [now, now],
        };
        final repository = createRepository(policy: officialExamLimit);

        final decisions = await Future.wait([
          repository.use(Feature.officialExam),
          repository.use(Feature.officialExam),
        ]);

        expect(decisions[0], isA<AllowedFeatureDecision>());
        expect(decisions[1], isA<DeniedFeatureDecision>());
        expect(storage.featureUses[Feature.officialExam], hasLength(3));
      });

      test('counts the uses saved before', () async {
        storage.featureUses = {
          Feature.officialExam: [now, now, now],
        };
        final repository = createRepository(policy: officialExamLimit);

        expect(
          await repository.use(Feature.officialExam),
          const DeniedFeatureDecision(
            FeatureDenialReason.usageLimitReached,
            limit: 3,
            unlocks: premiumUnlock,
          ),
        );
        expect(storage.featureUses[Feature.officialExam], hasLength(3));
      });

      test('tells watchers about a use', () async {
        final repository = createRepository(policy: officialExamLimit);
        final remaining = repository
            .watchAccess()
            .map(
              (access) => (access.decide(
                Feature.officialExam,
              ) as AllowedFeatureDecision).remaining,
            )
            .take(2)
            .toList();
        await pumpEventQueue();

        await repository.use(Feature.officialExam);

        expect(await remaining, [3, 2]);
      });

      test('a use that cannot be saved still counts', () async {
        final repository = createRepository(policy: officialExamLimit);
        storage.saveError = StateError('full');

        await repository.use(Feature.officialExam);

        expect(
          (await repository.watchAccess().first).decide(Feature.officialExam),
          isA<AllowedFeatureDecision>().having(
            (decision) => decision.remaining,
            'remaining',
            2,
          ),
        );
      });

      test('an owner uses it freely and nothing is recorded', () async {
        storage.purchases = [playPurchase];
        final repository = createRepository(policy: officialExamLimit);

        expect(
          await repository.use(Feature.officialExam),
          const AllowedFeatureDecision(grantedBy: Entitlement.premium),
        );
        expect(storage.featureUses, isEmpty);
      });

      test('counts from nothing when the copy cannot be read', () async {
        storage.loadError = StateError('broken');
        final repository = createRepository(policy: officialExamLimit);

        expect(
          await repository.use(Feature.officialExam),
          isA<AllowedFeatureDecision>(),
        );
      });
    });

    group('developer override', () {
      setUp(() => client.ownedGate = Completer());

      test('replaces the purchases when allowed', () async {
        storage.purchases = [playPurchase];
        final repository = createRepository(allowsOverride: true);

        await repository.setOverride(const {});

        expect(await ownedBy(repository), isEmpty);
        expect(await repository.watchOverride().first, isEmpty);
        expect(storage.entitlementOverride, isEmpty);

        await repository.setOverride(null);

        expect(await ownedBy(repository), {Entitlement.premium});
        expect(storage.entitlementOverride, isNull);
      });

      test('is kept but ignored when not allowed', () async {
        storage.entitlementOverride = {Entitlement.premium};
        final repository = createRepository();

        expect(await repository.watchOverride().first, {Entitlement.premium});
        expect(await ownedBy(repository), isEmpty);
      });

      test('a failed save throws and changes nothing', () async {
        final repository = createRepository(allowsOverride: true);
        storage.saveError = StateError('full');

        await expectLater(
          repository.setOverride({Entitlement.premium}),
          throwsStateError,
        );
        expect(await repository.watchOverride().first, isNull);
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

        expect(await ownedBy(repository), {Entitlement.premium});
        expect(storage.purchases, [playPurchase]);
        expect(events, ['save', 'finish premium']);
      });

      test('keeps the local copy when the store cannot be reached', () async {
        storage.purchases = [playPurchase];
        client.ownedError = const PurchaseStoreUnavailableException();
        final repository = createRepository();
        await pumpEventQueue();

        expect(await ownedBy(repository), {Entitlement.premium});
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

        expect(await ownedBy(repository), {Entitlement.premium});
      });
    });

    group('concurrent updates', () {
      final old = PurchasedStoreTransaction(
        productId: 'premium',
        purchasedAt: paidAt.subtract(const Duration(days: 400)),
        orderId: 'old',
      );

      test('a late restore cannot roll back a repurchase', () async {
        client.ownedGate = Completer();
        client.ownedTransactions = [old];
        final repository = createRepository();
        client.deliver(unfinishedPremium);
        await pumpEventQueue();
        expect(storage.purchases, [playPurchase]);
        client.ownedGate!.complete();
        await pumpEventQueue();
        expect(storage.purchases, [playPurchase]);
        expect(await repository.watchPurchases().first, [playPurchase]);
      });

      test(
        'ignores a snapshot older than the last successful restore',
        () async {
          final repository = createRepository();
          await pumpEventQueue();
          final first = Completer<List<PurchasedStoreTransaction>>();
          final second = Completer<List<PurchasedStoreTransaction>>();
          client.queries.addAll([first, second]);
          final earlier = repository.restore();
          final later = repository.restore();
          second.complete([unfinishedPremium]);
          expect(await later, {Entitlement.premium});
          first.complete([]);
          expect(await earlier, {Entitlement.premium});
          expect(storage.purchases, [playPurchase]);
        },
      );

      test('a slow save and a delivery never write concurrently', () async {
        final repository = createRepository();
        await pumpEventQueue();
        events.clear();
        final gate = storage.saveGate = Completer<void>();
        final restore = repository.restore();
        await pumpEventQueue();
        client.deliver(unfinishedPremium);
        await pumpEventQueue();
        expect(events, ['save']);
        gate.complete();
        await restore;
        await pumpEventQueue();
        expect(events, ['save', 'save', 'finish premium']);
        expect(storage.purchases, [playPurchase]);
      });

      test(
        'the newest purchase wins in any batch and after a replay',
        () async {
          client.ownedTransactions = [unfinishedPremium, old];
          createRepository();
          await pumpEventQueue();
          expect(storage.purchases, [playPurchase]);
          client.deliver(old);
          await pumpEventQueue();
          expect(storage.purchases, [playPurchase]);
        },
      );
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
      late StoreEntitlementRepository repository;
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
        expect(await ownedBy(repository), {Entitlement.premium});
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
        expect(await ownedBy(repository), {Entitlement.premium});
        // Not finished, so the store delivers it again on the next launch.
        expect(events, ['buy premium', 'save']);
      });

      test('is cancelled when Google Play reports it without a product', () {
        client.onBuy = (productId) =>
            client.deliver(const CancelledStoreTransaction(productId: ''));

        expect(
          repository.buy(offer),
          completion(const CancelledPurchaseOutcome()),
        );
      });

      test('is pending, then owned once paid', () async {
        client.onBuy = (productId) =>
            client.deliver(const PendingStoreTransaction(productId: 'premium'));

        expect(await repository.buy(offer), const PendingPurchaseOutcome());
        expect(await ownedBy(repository), isEmpty);

        client.deliver(unfinishedPremium);
        await pumpEventQueue();

        expect(await ownedBy(repository), {Entitlement.premium});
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
          const FailedStoreTransaction(
            productId: 'premium',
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
        expect(await ownedBy(repository), {Entitlement.premium});
      });

      test('never finishes nor delivers an unverified purchase', () async {
        client.onBuy = (productId) => client.deliver(
          const FailedStoreTransaction(
            productId: 'premium',
            failure: StoreFailure.unverified,
            needsFinishing: true,
          ),
        );

        expect(
          await repository.buy(offer),
          const FailedPurchaseOutcome(PurchaseFailureReason.unknown),
        );
        expect(events, ['buy premium']);
        expect(await ownedBy(repository), isEmpty);
      });

      test(
        'a stream error releases buy and a later payment still counts',
        () async {
          final request = repository.buy(offer);
          client.failStream();
          expect(
            await request,
            const FailedPurchaseOutcome(PurchaseFailureReason.storeUnavailable),
          );
          client.deliver(unfinishedPremium);
          await pumpEventQueue();
          expect(storage.purchases, [playPurchase]);
          expect(events.last, 'finish premium');
        },
      );

      test('stream closure releases buy, recovers ownership and prevents a new sheet', () async {
        final request = repository.buy(offer);
        client.ownedTransactions = [unfinishedPremium];
        await client.endStream();
        const unavailable = FailedPurchaseOutcome(
          PurchaseFailureReason.storeUnavailable,
        );
        expect(await request, unavailable);
        expect(await repository.buy(offer), unavailable);
        expect(client.boughtProductIds, ['premium']);
        await pumpEventQueue();
        expect(storage.purchases, [playPurchase]);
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

          expect(await ownedBy(repository), {Entitlement.premium});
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
            const PurchasedStoreTransaction(
              productId: 'old_product',
              needsFinishing: true,
            ),
          );
          await pumpEventQueue();

          expect(await ownedBy(repository), isEmpty);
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
          expect(await ownedBy(repository), {Entitlement.premium});
        },
      );

      test('returns the local copy without a store', () async {
        storage.purchases = [webPurchase];
        final repository = createRepository(withClient: false);

        expect(await repository.restore(), {Entitlement.premium});
      });
    });

    group('how long a purchase lasts', () {
      const aYear = Duration(days: 365);
      const premiumForAYear = FeaturePolicy(
        durations: {Entitlement.premium: aYear},
      );

      test(
        "ends after the policy's time, counted from the day it was paid",
        () async {
          client.ownedTransactions = [unfinishedPremium];
          final repository = createRepository(policy: premiumForAYear);
          await pumpEventQueue();

          final saved = storage.purchases.single;
          expect(saved.endsAt, paidAt.add(aYear));
          expect(await repository.watchPurchases().first, [saved]);
          expect(await ownedBy(repository), {Entitlement.premium});
        },
      );

      test(
        'a missing date never extends the same payment on restore',
        () async {
          var clock = now;
          client.ownedTransactions = [
            const PurchasedStoreTransaction(
              productId: 'premium',
              transactionId: 'a',
            ),
          ];
          final repository = createRepository(
            policy: premiumForAYear,
            clock: () => clock,
          );
          await pumpEventQueue();
          final first = storage.purchases.single;
          expect(first.endsAt, now.add(aYear));
          clock = now.add(aYear);
          expect(await repository.restore(), isEmpty);
          expect(storage.purchases.single, first);
          client.ownedTransactions = [
            const PurchasedStoreTransaction(
              productId: 'premium',
              transactionId: 'b',
            ),
          ];
          expect(await repository.restore(), {Entitlement.premium});
          expect(storage.purchases.single.endsAt, clock.add(aYear));
        },
      );

      test(
        'refresh rechecks the clock offline and keeps the receipt',
        () async {
          var clock = now;
          storage.purchases = [
            Purchase(
              entitlement: Entitlement.premium,
              store: PurchaseStore.web,
              endsAt: now.add(aYear),
            ),
          ];
          final repository = createRepository(
            withClient: false,
            clock: () => clock,
          );
          final observed = repository
              .watchAccess()
              .map((a) => a.owned)
              .take(2)
              .toList();
          await pumpEventQueue();
          clock = now.add(aYear);
          await repository.refreshAccess();
          expect(await observed, [
            {Entitlement.premium},
            <Entitlement>{},
          ]);
          expect(storage.purchases, hasLength(1));
          expect(events, isEmpty);
        },
      );

      test('watchers update at expiration with the app open', () async {
        var clock = now;
        final deadline = now.add(const Duration(milliseconds: 5));
        storage.purchases = [
          Purchase(
            entitlement: Entitlement.premium,
            store: PurchaseStore.web,
            endsAt: deadline,
          ),
        ];
        final repository = createRepository(
          withClient: false,
          clock: () => clock,
        );
        // Advance the clock only after the initial value has been observed.
        // Only the repository's timer can trigger the next emission.
        final access = StreamIterator(repository.watchAccess());
        addTearDown(access.cancel);
        expect(await access.moveNext(), isTrue);
        expect(access.current.owned, {Entitlement.premium});
        clock = deadline;
        expect(
          await access.moveNext().timeout(const Duration(seconds: 2)),
          isTrue,
        );
        expect(access.current.owned, isEmpty);
      });

      test('never ends when the policy says no time', () async {
        client.ownedTransactions = [unfinishedPremium];
        createRepository();
        await pumpEventQueue();

        expect(storage.purchases.single.endsAt, isNull);
      });

      test('gives nothing once it ended, and stays to show when', () async {
        final ended = Purchase(
          entitlement: Entitlement.premium,
          store: PurchaseStore.playStore,
          purchasedAt: now.subtract(aYear),
          endsAt: now,
        );
        storage.purchases = [ended];
        client.ownedGate = Completer();
        final repository = createRepository(policy: premiumForAYear);

        expect(await ownedBy(repository), isEmpty);
        expect(await repository.watchPurchases().first, [ended]);
      });

      test('restore leaves out a purchase that ended', () async {
        final repository = createRepository(policy: premiumForAYear);
        await pumpEventQueue();
        client.ownedTransactions = [
          PurchasedStoreTransaction(
            productId: 'premium',
            purchasedAt: now.subtract(const Duration(days: 400)),
          ),
        ];

        expect(await repository.restore(), isEmpty);
        expect(storage.purchases.single.endsAt, isNotNull);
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
      final repository = StoreEntitlementRepository(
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

final unfinishedPremium = PurchasedStoreTransaction(
  productId: 'premium',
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
  List<PurchasedStoreTransaction> ownedTransactions = [];
  final queries = <Completer<List<PurchasedStoreTransaction>>>[];
  Object? ownedError;
  void failStream() => _transactions.addError(StateError('connection lost'));
  Future<void> endStream() => _transactions.close();

  /// When set, [fetchOwnedPurchases] waits for it.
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
  Future<void> startPurchase(String productId) async {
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
  Future<List<PurchasedStoreTransaction>> fetchOwnedPurchases() async {
    if (queries.isNotEmpty) return queries.removeAt(0).future;
    await ownedGate?.future;
    if (ownedError case final error?) {
      throw error;
    }
    return ownedTransactions;
  }

  @override
  Future<void> finishTransaction(StoreTransaction transaction) async {
    _events.add('finish ${transaction.productId}');
  }
}

final class _MemoryEntitlementStorage implements EntitlementStorage {
  _MemoryEntitlementStorage(this._events);

  final List<String> _events;
  List<Purchase> purchases = [];
  Affiliate? affiliate;
  Map<Feature, List<DateTime>> featureUses = {};
  Set<Entitlement>? entitlementOverride;
  Object? loadError;
  Object? saveError;
  Completer<void>? saveGate;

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
    if (saveGate case final gate?) await gate.future;
    if (saveError case final error?) {
      throw error;
    }
    this.purchases = purchases;
  }

  @override
  Future<Affiliate?> loadAffiliate() async => affiliate;

  @override
  Future<Map<Feature, List<DateTime>>> loadFeatureUses() async {
    if (loadError case final error?) {
      throw error;
    }
    return {
      for (final MapEntry(:key, :value) in featureUses.entries) key: [...value],
    };
  }

  @override
  Future<void> recordFeatureUse(Feature feature, DateTime at) async {
    _events.add('use ${feature.id}');
    if (saveError case final error?) {
      throw error;
    }
    (featureUses[feature] ??= []).add(at);
  }

  @override
  Future<Set<Entitlement>?> loadOverride() async {
    if (loadError case final error?) {
      throw error;
    }
    return entitlementOverride;
  }

  @override
  Future<void> saveOverride(Set<Entitlement>? entitlements) async {
    if (saveError case final error?) {
      throw error;
    }
    entitlementOverride = entitlements;
  }

  @override
  Future<void> saveAffiliate(Affiliate? affiliate) async {
    if (saveError case final error?) {
      throw error;
    }
    this.affiliate = affiliate;
  }
}

/// What [repository] treats the user as owning.
Future<Set<Entitlement>> ownedBy(EntitlementRepository repository) async =>
    (await repository.watchAccess().first).owned;
