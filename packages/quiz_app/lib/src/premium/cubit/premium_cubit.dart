import 'package:bloc/bloc.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../../shared/state/stream_watching.dart';

/// The Premium sheet of one limited [feature]: why it stopped, what
/// [entitlement] gives, what it costs, and buying it (ADR 0012).
///
/// It decides everything the sheet shows from the app's policy and the
/// store, so the view only reads [PremiumState]. The sheet closes once
/// [PremiumState.isUnlocked], whether a purchase or something else (a
/// restore, the developer override) unlocked the feature.
final class PremiumCubit extends Cubit<PremiumState> with StreamWatching {
  PremiumCubit({
    required this.entitlementRepository,
    required this.feature,
    this.entitlement = Entitlement.premium,
  }) : super(PremiumState(feature: feature));

  final EntitlementRepository entitlementRepository;

  /// The feature the user tried to use.
  final Feature feature;

  /// What the sheet sells.
  final Entitlement entitlement;

  /// The offer the price came from, handed back to the store to buy it.
  PurchaseOffer? _offer;

  /// Follows what the user may use, and asks the store for the price.
  void watch() {
    listenTo(
      entitlementRepository.watchAccess(),
      onData: (access) => emit(
        state.copyWith(
          freeUses: () => _spentFreeUses(access),
          benefits: _benefits(access.policy),
          isUnlocked: access.decide(feature) is AllowedFeatureDecision,
        ),
      ),
      // Without the policy the sheet still sells: it shows the generic title.
      onError: (_) {},
    );
    loadOffer();
  }

  /// Asks the store what [entitlement] costs, again after a failure.
  Future<void> loadOffer() async {
    _offer = null;
    emit(state.copyWith(offer: PremiumOfferStatus.loading, price: () => null));
    try {
      final offer = await entitlementRepository.offerFor(entitlement);
      if (isClosed) return;
      _offer = offer;
      emit(
        state.copyWith(
          offer: offer == null
              ? PremiumOfferStatus.notForSale
              : PremiumOfferStatus.ready,
          price: () => offer?.price.formatted,
        ),
      );
    } on PurchaseStoreUnavailableException catch (error, stackTrace) {
      addError(error, stackTrace);
      if (isClosed) return;
      emit(state.copyWith(offer: PremiumOfferStatus.storeUnavailable));
    }
  }

  /// Opens the store's payment sheet for the loaded offer. A second tap while
  /// the store is open is ignored.
  Future<void> buy() async {
    final offer = _offer;
    if (offer == null || state.purchase == PremiumPurchaseStatus.buying) {
      return;
    }
    emit(state.copyWith(purchase: PremiumPurchaseStatus.buying));
    final outcome = await entitlementRepository.buy(offer);
    if (isClosed) return;
    emit(
      state.copyWith(
        purchase: switch (outcome) {
          // The access that follows unlocks the feature and closes the sheet.
          CompletedPurchaseOutcome() ||
          CancelledPurchaseOutcome() => PremiumPurchaseStatus.idle,
          PendingPurchaseOutcome() => PremiumPurchaseStatus.pending,
          FailedPurchaseOutcome(:final reason) => switch (reason) {
            PurchaseFailureReason.storeUnavailable =>
              PremiumPurchaseStatus.storeUnavailable,
            PurchaseFailureReason.paymentNotAllowed =>
              PremiumPurchaseStatus.paymentNotAllowed,
            PurchaseFailureReason.offerUnavailable ||
            PurchaseFailureReason.unknown => PremiumPurchaseStatus.failed,
          },
        },
      ),
    );
    if (outcome case FailedPurchaseOutcome(
      reason: PurchaseFailureReason.offerUnavailable,
    )) {
      // The price changed or a discount expired: show the store's new one.
      await loadOffer();
    }
  }

  /// The free uses the user has spent, when that is why [feature] stopped: a
  /// lifetime limit. Null for any other reason.
  int? _spentFreeUses(FeatureAccess access) {
    final decision = access.decide(feature);
    final freeRule = access.policy.ruleFor(feature, const {});
    return switch ((decision, freeRule)) {
      (
        DeniedFeatureDecision(reason: FeatureDenialReason.usageLimitReached),
        UsageLimitFeatureRule(:final maxUses, window: null),
      ) =>
        maxUses,
      _ => null,
    };
  }

  /// The features [entitlement] gives more of than free, [feature] first.
  List<Feature> _benefits(FeaturePolicy policy) {
    final granted = policy.grants[entitlement] ?? const {};
    bool improves(Feature candidate) => switch (granted[candidate]) {
      null || LockedFeatureRule() => false,
      final rule => rule != policy.ruleFor(candidate, const {}),
    };
    return [
      if (improves(feature)) feature,
      for (final candidate in Feature.values)
        if (candidate != feature && improves(candidate)) candidate,
    ];
  }
}

/// Whether the price is known.
enum PremiumOfferStatus {
  /// Asking the store.
  loading,

  /// [PremiumState.price] is what the store charges.
  ready,

  /// This store doesn't sell it, as on the web.
  notForSale,

  /// The store can't be reached. The user may try again.
  storeUnavailable,
}

/// How the last attempt to buy is going.
enum PremiumPurchaseStatus {
  /// No attempt, or the user closed the store's payment sheet.
  idle,

  /// The store's payment sheet is open.
  buying,

  /// The store took the order, and the payment finishes later.
  pending,

  /// The store couldn't be reached.
  storeUnavailable,

  /// This device or account may not pay, such as with parental controls.
  paymentNotAllowed,

  /// Anything else went wrong.
  failed,
}

/// What the Premium sheet shows.
@immutable
final class PremiumState extends Equatable {
  PremiumState({
    required this.feature,
    this.freeUses,
    Iterable<Feature> benefits = const [],
    this.offer = PremiumOfferStatus.loading,
    this.price,
    this.purchase = PremiumPurchaseStatus.idle,
    this.isUnlocked = false,
  }) : benefits = List.unmodifiable(benefits);

  /// The feature the user tried to use.
  final Feature feature;

  /// How many free uses the user spent, to title the sheet "Has hecho tus 3
  /// exámenes oficiales gratis". Null when that isn't why it stopped.
  final int? freeUses;

  /// What Premium gives, [feature] first.
  final List<Feature> benefits;

  final PremiumOfferStatus offer;

  /// The price as the store formats it, such as "9,99 €", when [offer] is
  /// ready.
  final String? price;

  final PremiumPurchaseStatus purchase;

  /// The user may now use [feature]: the sheet closes.
  final bool isUnlocked;

  /// Whether the buy button works: the price is known and the store isn't
  /// already open.
  bool get canBuy =>
      offer == PremiumOfferStatus.ready &&
      purchase != PremiumPurchaseStatus.buying;

  PremiumState copyWith({
    int? Function()? freeUses,
    Iterable<Feature>? benefits,
    PremiumOfferStatus? offer,
    String? Function()? price,
    PremiumPurchaseStatus? purchase,
    bool? isUnlocked,
  }) {
    return PremiumState(
      feature: feature,
      freeUses: freeUses == null ? this.freeUses : freeUses(),
      benefits: benefits ?? this.benefits,
      offer: offer ?? this.offer,
      price: price == null ? this.price : price(),
      purchase: purchase ?? this.purchase,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }

  @override
  List<Object?> get props => [
    feature,
    freeUses,
    benefits,
    offer,
    price,
    purchase,
    isUnlocked,
  ];
}
