import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_presets/cubit/custom_preset_access_cubit.dart';
import 'package:quiz_app/src/shared/feature_availability.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

const _premiumPresets = FeaturePolicy(
  free: {Feature.customPreset: LockedFeatureRule()},
  grants: {
    Entitlement.premium: {Feature.customPreset: UnlimitedFeatureRule()},
  },
);

void main() {
  late FakeEntitlementRepository entitlements;

  setUp(() {
    entitlements = FakeEntitlementRepository.closedAfterTest(
      policy: _premiumPresets,
    );
  });

  Future<CustomPresetAccessCubit> watching() async {
    final cubit = CustomPresetAccessCubit(entitlementRepository: entitlements)
      ..watch();
    addTearDown(cubit.close);
    await pumpEventQueue();
    return cubit;
  }

  test('allows saving where the app limits nothing', () async {
    entitlements = FakeEntitlementRepository.closedAfterTest();
    final cubit = await watching();

    expect(cubit.state, const FeatureAvailable());
    expect(await cubit.claimSave(), isTrue);
  });

  test('offers Premium where saving needs it, and refuses to save', () async {
    final cubit = await watching();

    expect(
      cubit.state,
      const FeatureLocked(
        feature: Feature.customPreset,
        entitlement: Entitlement.premium,
      ),
    );
    expect(await cubit.claimSave(), isFalse);
  });

  test('allows saving as soon as the user owns Premium', () async {
    final cubit = await watching();

    await entitlements.setOverride({Entitlement.premium});
    await pumpEventQueue();

    expect(cubit.state, const FeatureAvailable(grantedBy: Entitlement.premium));
    expect(await cubit.claimSave(), isTrue);
  });
}
