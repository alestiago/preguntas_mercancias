import 'package:bloc/bloc.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../../shared/state/stream_watching.dart';

/// The Premium sheet of one limited [feature]: what [entitlement] gives,
/// what it costs and until when, and buying it (ADR 0012).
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
          benefits: _benefits(access.policy),
          endsAt: () => access.policy.expirationFor(entitlement, access.at),
          isUnlocked: access.decide(feature) is AllowedFeatureDecision,
        ),
      ),
      // Without the policy the sheet still sells, without the benefits.
      onError: (_) {},
    );
    loadOffer();
  }

  /// Asks the store what [entitlement] costs, again after a failure.
  Future<void> loadOffer() async {
    _offer = null;
    emit(
      state.copyWith(
        offerStatus: PremiumOfferStatus.loading,
        price: () => null,
      ),
    );
    try {
      final offer = await entitlementRepository.offerFor(entitlement);
      if (isClosed) return;
      _offer = offer;
      emit(
        state.copyWith(
          offerStatus: offer == null
              ? PremiumOfferStatus.notForSale
              : PremiumOfferStatus.ready,
          price: () => offer?.price.formatted,
        ),
      );
    } on PurchaseStoreUnavailableException catch (error, stackTrace) {
      addError(error, stackTrace);
      if (isClosed) return;
      emit(state.copyWith(offerStatus: PremiumOfferStatus.storeUnavailable));
    }
  }

  /// Opens the store's payment sheet for the loaded offer. A second tap while
  /// the store is open is ignored.
  Future<void> buy() async {
    final offer = _offer;
    if (offer == null || state.purchaseStatus == PremiumPurchaseStatus.buying) {
      return;
    }
    emit(state.copyWith(purchaseStatus: PremiumPurchaseStatus.buying));
    final outcome = await entitlementRepository.buy(offer);
    if (isClosed) return;
    emit(
      state.copyWith(
        purchaseStatus: switch (outcome) {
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
    Iterable<Feature> benefits = const [],
    this.endsAt,
    this.offerStatus = PremiumOfferStatus.loading,
    this.price,
    this.purchaseStatus = PremiumPurchaseStatus.idle,
    this.isUnlocked = false,
  }) : benefits = List.unmodifiable(benefits);

  /// The feature the user tried to use.
  final Feature feature;

  /// What Premium gives, [feature] first.
  final List<Feature> benefits;

  /// When Premium would end if bought now. Null when it never ends.
  final DateTime? endsAt;

  final PremiumOfferStatus offerStatus;

  /// The price as the store formats it, such as "9,99 €", when [offerStatus] is
  /// ready.
  final String? price;

  final PremiumPurchaseStatus purchaseStatus;

  /// The user may now use [feature]: the sheet closes.
  final bool isUnlocked;

  /// Whether the buy button works: the price is known and the store isn't
  /// already open.
  bool get canBuy =>
      offerStatus == PremiumOfferStatus.ready &&
      purchaseStatus != PremiumPurchaseStatus.buying;

  PremiumState copyWith({
    Iterable<Feature>? benefits,
    DateTime? Function()? endsAt,
    PremiumOfferStatus? offerStatus,
    String? Function()? price,
    PremiumPurchaseStatus? purchaseStatus,
    bool? isUnlocked,
  }) {
    return PremiumState(
      feature: feature,
      benefits: benefits ?? this.benefits,
      endsAt: endsAt == null ? this.endsAt : endsAt(),
      offerStatus: offerStatus ?? this.offerStatus,
      price: price == null ? this.price : price(),
      purchaseStatus: purchaseStatus ?? this.purchaseStatus,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }

  @override
  List<Object?> get props => [
    feature,
    benefits,
    endsAt,
    offerStatus,
    price,
    purchaseStatus,
    isUnlocked,
  ];
}
