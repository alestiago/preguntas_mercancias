import 'dart:async';
import 'dart:developer' as developer;

import 'package:dart_kit/dart_kit.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import 'client/purchase_ownership_client.dart';
import 'client/store_client.dart';
import 'client/store_client_exception.dart';
import 'client/web_store_client.dart';
import 'entitlement_repository.dart';
import 'models/purchase.dart';
import 'models/purchase_offer.dart';
import 'models/purchase_outcome.dart';
import 'purchases/purchase_coordinator.dart';
import 'purchases/purchase_end_timer.dart';
import 'purchases/purchase_reconciler.dart';
import 'storage/entitlement_storage.dart';
import 'storage/local_value.dart';
import 'storage/shared_preferences_entitlement_storage.dart';
import 'store_unavailable_exception.dart';

/// [EntitlementRepository] over the device's store ([StoreClient]) and a
/// local copy ([EntitlementStorage]), under one app's [policy].
///
/// The access counts the purchases that haven't ended, or in a debug build
/// ([allowsOverride]) the developer override when one is set, and the uses
/// saved in the local copy. The verified expiry takes precedence over the
/// fallback duration in [policy].
///
/// An entitlement's store product has the entitlement's id as its product ID:
/// [Entitlement.premium] is the product "premium" on every store.
///
/// On creation it reads the local copy, listens to the store's transactions,
/// and syncs with the store: the store's answer replaces the purchases of
/// that store in the local copy, so a refunded purchase goes away. Purchases
/// from other stores stay. A failed sync changes nothing.
///
/// Without a client nothing is
/// for sale: [offerFor] returns null, and [restore] returns what the local
/// copy has. Without an ownership client, recovery and transfers report
/// [OwnershipFailure.unavailable].
final class StoreEntitlementRepository implements EntitlementRepository {
  StoreEntitlementRepository({
    required this._storage,
    StoreClient? client,
    this._ownershipClient,
    this.policy = FeaturePolicy.unrestricted,
    this.allowsOverride = false,
    DateTime Function()? now,
  }) : _client = client,
       _now = now ?? DateTime.now {
    _purchases = LocalValue(
      load: () async => List.unmodifiable(await _storage.loadPurchases()),
      fallback: const [],
      onLoadError: _log,
    );
    _uses = LocalValue(
      load: _storage.loadFeatureUses,
      fallback: const {},
      onLoadError: _log,
    );
    _override = LocalValue(
      load: _storage.loadOverride,
      fallback: null,
      onLoadError: _log,
    );
    _endTimer = PurchaseEndTimer(
      purchases: _purchases.watch(),
      now: _now,
      onEnd: refreshAccess,
    );
    if (client != null) {
      _coordinator = PurchaseCoordinator(
        client: client,
        reconciler: PurchaseReconciler(client.store, policy),
        purchases: _purchases,
        storage: _storage,
        now: _now,
        log: _log,
      );
    }
  }

  /// Use a fresh instance per web identity. Free usage stays device-scoped.
  /// Both clients must belong to the same account.
  factory StoreEntitlementRepository.web({
    required WebStoreClient client,
    PurchaseOwnershipClient? ownershipClient,
    required String keyPrefix,
    required FeaturePolicy policy,
    bool allowsOverride = false,
  }) {
    if (ownershipClient != null && ownershipClient.userId != client.userId) {
      throw ArgumentError('Store and ownership clients must share an account.');
    }
    return StoreEntitlementRepository(
      storage: SharedPreferencesEntitlementStorage(
        keyPrefix: keyPrefix,
        webAccount: (userId: client.userId, bankId: client.bankId),
      ),
      client: client,
      ownershipClient: ownershipClient,
      policy: policy,
      allowsOverride: allowsOverride,
    );
  }

  final EntitlementStorage _storage;
  final StoreClient? _client;
  final PurchaseOwnershipClient? _ownershipClient;
  final DateTime Function() _now;

  /// The app's rules: what is free, what each entitlement gives, and for how
  /// long.
  final FeaturePolicy policy;

  /// Whether the developer override counts. Only in debug builds, so a
  /// release build never unlocks what wasn't bought, even with the override
  /// saved.
  final bool allowsOverride;

  /// What the user bought. Only the coordinator changes it.
  late final LocalValue<List<Purchase>> _purchases;
  late final LocalValue<Map<Feature, List<DateTime>>> _uses;
  late final LocalValue<Set<Entitlement>?> _override;

  /// Talks to the store, when there is one.
  PurchaseCoordinator? _coordinator;
  late final PurchaseEndTimer _endTimer;

  /// The last [use] call, so the next one waits for it.
  Future<void> _lastUse = Future.value();

  @override
  Future<void> refreshAccess() =>
      // Both access and the receipt in Ajustes re-read the time.
      _purchases.notify();

  @override
  Stream<FeatureAccess> watchAccess() => Rx.combineLatest3(
    _purchases.watch(),
    _uses.watch(),
    _override.watch(),
    (purchases, uses, override) =>
        _access(purchases: purchases, uses: uses, override: override),
  );

  @override
  Future<FeatureDecision> use(Feature feature) {
    final result = _lastUse.then((_) => _use(feature));
    _lastUse = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Stream<Set<Entitlement>?> watchOverride() => _override.watch();

  @override
  Future<void> setOverride(Set<Entitlement>? entitlements) async {
    await _storage.saveOverride(entitlements);
    await _override.write(
      entitlements == null ? null : Set.unmodifiable(entitlements),
    );
  }

  @override
  Stream<List<Purchase>> watchPurchases() => _purchases.watch();

  @override
  Future<PurchaseOffer?> offerFor(Entitlement entitlement) async {
    final client = _client;
    if (client == null) {
      return null;
    }
    final products = await _askStore(() => client.products({entitlement.id}));
    final product = products
        .where((product) => product.id == entitlement.id)
        .firstOrNull;
    if (product == null) {
      return null;
    }
    return PurchaseOffer(
      id: product.id,
      entitlement: entitlement,
      price: product.price,
    );
  }

  @override
  Future<PurchaseOutcome> buy(PurchaseOffer offer) async {
    final coordinator = _coordinator;
    if (coordinator == null) {
      return const FailedPurchaseOutcome(
        PurchaseFailureReason.storeUnavailable,
      );
    }
    return coordinator.buy(offer.id);
  }

  @override
  Future<Set<Entitlement>> restore() async {
    final coordinator = _coordinator;
    final purchases = coordinator == null
        ? await _purchases.read()
        : await _askStore(coordinator.sync);
    return entitlementsOf(purchases, _now());
  }

  PurchaseOwnershipClient get _ownership =>
      _ownershipClient ??
      (throw const OwnershipException(OwnershipFailure.unavailable));

  /// Request IDs are opaque and reveal nothing about receipt eligibility.
  Future<String> startRecovery(String email) async {
    if (email.trim().isEmpty) {
      throw const OwnershipException(OwnershipFailure.invalid);
    }
    return _ownership.startRecovery(email.trim());
  }

  Future<OwnershipOutcome> confirmRecovery({
    required String requestId,
    required String code,
    required bool confirm,
  }) async {
    if (!confirm) throw const OwnershipException(OwnershipFailure.cancelled);
    if (requestId.isEmpty || !RegExp(r'^[0-9]{8}$').hasMatch(code)) {
      throw const OwnershipException(OwnershipFailure.invalid);
    }
    return _refreshOwnership(
      await _ownership.confirmRecovery(
        requestId: requestId,
        code: code,
        confirm: confirm,
      ),
    );
  }

  Future<OwnershipOutcome> transferPurchase({
    required String purchaseId,
    required String sourceToken,
    required bool consent,
  }) async {
    if (!consent) throw const OwnershipException(OwnershipFailure.cancelled);
    if (purchaseId.isEmpty || sourceToken.isEmpty) {
      throw const OwnershipException(OwnershipFailure.invalid);
    }
    return _refreshOwnership(
      await _ownership.transferPurchase(
        purchaseId: purchaseId,
        sourceToken: sourceToken,
        consent: consent,
      ),
    );
  }

  Future<OwnershipOutcome> _refreshOwnership(bool requiresReview) async {
    if (requiresReview) return OwnershipOutcome.requiresReview;
    try {
      await restore();
      return OwnershipOutcome.applied;
    } on StoreUnavailableException {
      // The ownership change already succeeded. Retry only the read.
      return OwnershipOutcome.refreshPending;
    }
  }

  @override
  Future<void> close() async {
    await Future.wait([_endTimer.close(), ?_coordinator?.close()]);
    await _lastUse;
    await Future.wait([_purchases.close(), _uses.close(), _override.close()]);
  }

  Future<FeatureDecision> _use(Feature feature) async {
    final uses = await _uses.read();
    final access = _access(
      purchases: await _purchases.read(),
      uses: uses,
      override: await _override.read(),
    );
    final (:decision, :recordsUse) = access.use(feature);
    if (recordsUse) {
      // Counted at once, saved after: a use that can't be saved still counts
      // until the app closes.
      await _uses.write(
        Map.unmodifiable({
          ...uses,
          feature: [...?uses[feature], access.at],
        }),
      );
      try {
        await _storage.recordFeatureUse(feature, access.at);
      } on Object catch (error, stackTrace) {
        _log(error, stackTrace);
      }
    }
    return decision;
  }

  FeatureAccess _access({
    required List<Purchase> purchases,
    required Map<Feature, List<DateTime>> uses,
    required Set<Entitlement>? override,
  }) {
    final at = _now();
    return FeatureAccess(
      policy: policy,
      owned:
          (allowsOverride ? override : null) ?? entitlementsOf(purchases, at),
      uses: uses,
      at: at,
    );
  }

  /// Runs [call] on the store, turning a failure into what features see: a
  /// [StoreUnavailableException].
  static Future<T> _askStore<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on StoreClientException catch (error) {
      throw StoreUnavailableException(error);
    }
  }

  static void _log(Object error, [StackTrace? stackTrace]) {
    developer.log(
      'Entitlement step failed',
      name: 'entitlement_repository',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
