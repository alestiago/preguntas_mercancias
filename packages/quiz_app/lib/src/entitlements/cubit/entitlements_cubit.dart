import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:settings_repository/settings_repository.dart';

import '../../shared/state/stream_watching.dart';

/// What the user owns, as the app decides with it: what they bought or, in a
/// debug build, the entitlements a developer chose in Ajustes to test the
/// app with. The app provides one for every screen.
///
/// It is the [EntitlementRepository] that `FeatureAccess` reads, so a
/// feature asks `FeatureAccess` as always and never learns about the
/// override. Until purchases are connected (plan C01), the user owns
/// nothing.
final class EntitlementsCubit extends Cubit<EntitlementsState>
    with StreamWatching
    implements EntitlementRepository {
  EntitlementsCubit({
    required this.settingsRepository,
    this.allowsOverride = kDebugMode,
  }) : super(const EntitlementsState()) {
    if (allowsOverride) {
      listenTo(
        settingsRepository.watchEntitlementOverride(),
        onData: (entitlementOverride) => emit(
          EntitlementsState(
            owned: state.owned,
            developerOverride: entitlementOverride,
          ),
        ),
        // A failed read keeps what was there: the real entitlements.
        onError: (_) {},
      );
    }
  }

  final SettingsRepository settingsRepository;

  /// Whether the developer override counts. Only in debug builds, so a
  /// release build never unlocks what wasn't bought.
  final bool allowsOverride;

  @override
  Future<Set<Entitlement>> current() async => state.entitlements;

  /// Tests the app as if the user owned exactly [entitlements], or with what
  /// they really own when null. A failed write is reported, not thrown: the
  /// option stays as it was.
  Future<void> setOverride(Set<Entitlement>? entitlements) async {
    try {
      await settingsRepository.setEntitlementOverride(entitlements);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}

final class EntitlementsState extends Equatable {
  const EntitlementsState({this.owned = const {}, this.developerOverride});

  /// What the user bought.
  final Set<Entitlement> owned;

  /// What a developer chose to test with, or null to use [owned].
  final Set<Entitlement>? developerOverride;

  /// What the app treats the user as owning.
  Set<Entitlement> get entitlements => developerOverride ?? owned;

  @override
  List<Object?> get props => [owned, developerOverride];
}
