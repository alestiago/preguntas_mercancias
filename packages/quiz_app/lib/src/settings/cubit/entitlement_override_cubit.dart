import 'package:bloc/bloc.dart';
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../../shared/state/stream_watching.dart';

/// The developer option "Probar como": the entitlements a developer chose to
/// test the app with, or null to use what the user bought.
///
/// The repository applies the override to every feature's access, and only
/// in debug builds (ADR 0012), so features never learn about it.
final class EntitlementOverrideCubit extends Cubit<Set<Entitlement>?>
    with StreamWatching {
  EntitlementOverrideCubit({required this.entitlementRepository})
    : super(null) {
    listenTo(
      entitlementRepository.watchOverride(),
      onData: emit,
      // A failed read leaves the choice at "Real", as the repository does.
      onError: (_) {},
    );
  }

  final EntitlementRepository entitlementRepository;

  /// Tests the app as if the user owned exactly [entitlements], or with what
  /// they bought when null. A failed write is reported, not thrown: the
  /// option stays as it was.
  Future<void> setOverride(Set<Entitlement>? entitlements) async {
    try {
      await entitlementRepository.setOverride(entitlements);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
