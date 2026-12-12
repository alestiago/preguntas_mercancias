import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  Finder segment(String label) => find.descendant(
    of: find.byKey(SettingsPage.entitlementOverrideKey),
    matching: find.text(label),
  );

  // Through the whole app, which provides the entitlements to every screen.
  testWidgets('a developer chooses the entitlements to test with', (
    tester,
  ) async {
    final settingsRepository = FakeSettingsRepository.closedAfterTest(
      onboardingCompleted: true,
    );
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      settingsRepository: settingsRepository,
    );
    await QuizAppRobot(tester).openSettings();
    await tester.ensureVisible(find.byKey(SettingsPage.entitlementOverrideKey));
    await tester.pumpAndSettle();

    expect(find.text('Probar como'), findsOneWidget);
    expect(settingsRepository.entitlementOverride, isNull);

    await tester.tap(segment('Premium'));
    await tester.pumpAndSettle();
    expect(settingsRepository.entitlementOverride, {Entitlement.premium});

    await tester.tap(segment('Gratis'));
    await tester.pumpAndSettle();
    expect(settingsRepository.entitlementOverride, isEmpty);

    await tester.tap(segment('Real'));
    await tester.pumpAndSettle();
    expect(settingsRepository.entitlementOverride, isNull);
  });
}
