import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../../shared/state/stream_watching.dart';

/// What each feature allows the user and how much they used of it, for the
/// limits page (ADR 0012).
///
/// Follows the access, so a use, a purchase or the developer override shows
/// at once. A window that ends while the page is open is not refreshed: the
/// limits are those of the moment the access was built ([FeatureLimits.at]).
final class FeatureLimitsCubit extends Cubit<AsyncState<FeatureLimits>>
    with StreamWatching {
  FeatureLimitsCubit({required this.entitlementRepository})
    : super(const AsyncState.loading());

  final EntitlementRepository entitlementRepository;

  /// Starts following the access, again after a failure.
  void watch() {
    if (state is! AsyncLoading<FeatureLimits>) {
      emit(const AsyncState.loading());
    }
    listenTo(
      entitlementRepository.watchAccess(),
      onData: (access) => emit(AsyncState.data(FeatureLimits.of(access))),
      onError: (error) => emit(AsyncState.failure(error)),
    );
  }
}

/// The usage of every feature at one moment.
final class FeatureLimits extends Equatable {
  FeatureLimits({required Map<Feature, FeatureUsage> usages, required this.at})
    : usages = Map.unmodifiable(usages);

  /// The usage of every feature in [access], in the order of
  /// [Feature.values].
  factory FeatureLimits.of(FeatureAccess access) => FeatureLimits(
    usages: {
      for (final feature in Feature.values) feature: access.usageOf(feature),
    },
    at: access.at,
  );

  /// Every feature, in the order of [Feature.values].
  final Map<Feature, FeatureUsage> usages;

  /// The moment the usages are counted at.
  final DateTime at;

  @override
  List<Object?> get props => [usages, at];
}
