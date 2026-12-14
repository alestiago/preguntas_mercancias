import 'package:bloc/bloc.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../../shared/feature_availability.dart';
import '../../shared/state/stream_watching.dart';

/// Whether the user may save a preset, a new one or changes to one that
/// exists: `Feature.customPreset`, which an app's policy may limit (ADR
/// 0012).
///
/// Its state is null when the app turned it off and nothing unlocks it.
/// Deleting a preset is never limited.
final class CustomPresetAccessCubit extends Cubit<FeatureAvailability?>
    with StreamWatching {
  CustomPresetAccessCubit({required this.entitlementRepository})
    : super(const FeatureAvailable());

  final EntitlementRepository entitlementRepository;

  /// Follows what the user may do. Until the access loads, and if it fails,
  /// saving stays possible: [claimSave] decides for good.
  void watch() {
    listenTo(
      entitlementRepository.watchAccess(),
      onData: (access) => emit(
        FeatureAvailability.of(
          access.decide(Feature.customPreset),
          feature: Feature.customPreset,
        ),
      ),
      onError: (_) {},
    );
  }

  /// Spends what saving a preset costs, and returns whether it may be
  /// saved. When it may not, the state already shows why.
  Future<bool> claimSave() async {
    final decision = await entitlementRepository.use(Feature.customPreset);
    return decision is AllowedFeatureDecision;
  }
}
