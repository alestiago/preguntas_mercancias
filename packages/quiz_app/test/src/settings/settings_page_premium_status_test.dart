import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  Future<void> openSettings(
    WidgetTester tester, {
    List<Purchase> purchases = const [],
  }) async {
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      entitlementRepository: FakeEntitlementRepository.closedAfterTest(
        purchases: purchases,
      ),
    );
    await QuizAppRobot(tester).openSettings();
  }

  testWidgets('says how long is left of Premium', (tester) async {
    await openSettings(
      tester,
      purchases: [
        Purchase(
          entitlement: Entitlement.premium,
          store: StorePlatform.playStore,
          // Half a day more, so a slow test still counts 30 whole days.
          endsAt: DateTime.now().add(const Duration(days: 30, hours: 12)),
        ),
      ],
    );

    expect(find.byKey(SettingsPage.premiumStatusKey), findsOne);
    expect(find.text('Te quedan 30 días de Premium'), findsOne);
    expect(find.textContaining('Hasta el '), findsOne);
  });

  testWidgets('says when Premium ended', (tester) async {
    await openSettings(
      tester,
      purchases: [
        Purchase(
          entitlement: Entitlement.premium,
          store: StorePlatform.playStore,
          endsAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ],
    );

    expect(find.text('Tu Premium ha terminado'), findsOne);
    expect(find.textContaining('Terminó el '), findsOne);
  });

  testWidgets('says nothing of Premium to a user who never bought it', (
    tester,
  ) async {
    await openSettings(tester);

    expect(find.byKey(SettingsPage.premiumStatusKey), findsNothing);
  });
}
