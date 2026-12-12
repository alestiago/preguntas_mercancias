import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  Finder segment(String label) => find.descendant(
    of: find.byKey(SettingsPage.entitlementOverrideKey),
    matching: find.text(label),
  );

  // Through the whole app, which provides the repository to every screen.
  testWidgets('a developer chooses the entitlements to test with', (
    tester,
  ) async {
    final entitlementRepository = FakeEntitlementRepository.closedAfterTest();
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      entitlementRepository: entitlementRepository,
    );
    await QuizAppRobot(tester).openSettings();
    await tester.ensureVisible(find.byKey(SettingsPage.entitlementOverrideKey));
    await tester.pumpAndSettle();

    expect(find.text('Probar como'), findsOneWidget);
    expect(entitlementRepository.entitlementOverride, isNull);

    await tester.tap(segment('Premium'));
    await tester.pumpAndSettle();
    expect(entitlementRepository.entitlementOverride, {Entitlement.premium});

    await tester.tap(segment('Gratis'));
    await tester.pumpAndSettle();
    expect(entitlementRepository.entitlementOverride, isEmpty);

    await tester.tap(segment('Real'));
    await tester.pumpAndSettle();
    expect(entitlementRepository.entitlementOverride, isNull);
  });
}
