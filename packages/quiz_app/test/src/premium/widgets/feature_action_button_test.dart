import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';
import 'package:quiz_app/src/premium/widgets/feature_action_button.dart';
import 'package:quiz_app/src/premium/widgets/premium_icon.dart';
import 'package:quiz_app/src/shared/feature_availability.dart';
import 'package:quiz_app/testing.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

const _threeOfficialExams = FeaturePolicy(
  free: {Feature.officialExam: UsageLimitFeatureRule(3)},
  grants: {
    Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
  },
);

const _locked = FeatureLocked(
  feature: Feature.officialExam,
  entitlement: Entitlement.premium,
  spentLimit: 3,
);

void main() {
  late FakeEntitlementRepository entitlements;
  late int pressed;
  late int unlocked;

  setUp(() {
    entitlements = FakeEntitlementRepository.closedAfterTest(
      policy: _threeOfficialExams,
      uses: {Feature.officialExam: List.filled(3, DateTime(2026, 12, 1))},
    );
    pressed = 0;
    unlocked = 0;
  });

  Future<void> pump(
    WidgetTester tester,
    FeatureAvailability? availability, {
    bool enabled = true,
  }) => tester.pumpLocalizedPage(
    Scaffold(
      body: Center(
        child: FeatureActionButton(
          availability: availability,
          onPressed: enabled ? () => pressed++ : null,
          onUnlocked: () => unlocked++,
          child: const Text('Empezar'),
        ),
      ),
    ),
    providers: [
      RepositoryProvider<EntitlementRepository>.value(value: entitlements),
    ],
  );

  Finder premiumMark() => find.byType(PremiumIcon);

  testWidgets('a free action is a plain button that runs it', (tester) async {
    await pump(tester, const FeatureAvailable());

    expect(premiumMark(), findsNothing);
    await tester.tap(find.text('Empezar'));
    expect(pressed, 1);
  });

  testWidgets('a counted or bought action is Premium\'s, and runs at once', (
    tester,
  ) async {
    for (final availability in const [
      FeatureAvailable(remaining: 2, limit: 3),
      FeatureAvailable(grantedBy: Entitlement.premium),
    ]) {
      await pump(tester, availability);

      expect(premiumMark(), findsOne, reason: '$availability');
      await tester.tap(find.text('Empezar'));
      await tester.pumpAndSettle();
      expect(find.byType(PremiumSheetView), findsNothing);
    }
    expect(pressed, 2);
  });

  testWidgets('a locked action offers Premium, and says when it unlocks', (
    tester,
  ) async {
    await pump(tester, _locked);

    expect(premiumMark(), findsOne);
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    expect(find.byType(PremiumSheetView), findsOne);
    expect(pressed, 0);

    await tester.tap(find.byKey(PremiumSheetView.buyButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumSheetView), findsNothing);
    expect(unlocked, 1);
    expect(pressed, 0);
  });

  testWidgets('closing the sheet without buying unlocks nothing', (
    tester,
  ) async {
    await pump(tester, _locked);

    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();
    await tester.tapOutsideModal();

    expect(find.byType(PremiumSheetView), findsNothing);
    expect(unlocked, 0);
  });

  testWidgets('a disabled locked action opens nothing', (tester) async {
    await pump(tester, _locked, enabled: false);

    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumSheetView), findsNothing);
  });

  testWidgets('an action the app turned off is disabled', (tester) async {
    await pump(tester, null);

    expect(premiumMark(), findsNothing);
    await tester.tap(find.text('Empezar'));
    expect(pressed, 0);
  });
}
