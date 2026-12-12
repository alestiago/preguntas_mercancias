import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/premium/premium_sheet.dart';
import 'package:quiz_app/testing.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';

const _threeOfficialExams = FeaturePolicy(
  free: {Feature.officialExam: UsageLimitFeatureRule(3)},
  grants: {
    Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
  },
);

void main() {
  late FakeEntitlementRepository entitlements;

  setUp(() {
    entitlements = FakeEntitlementRepository.closedAfterTest(
      policy: _threeOfficialExams,
      uses: {Feature.officialExam: List.filled(3, DateTime(2026, 12, 1))},
    );
  });

  /// Opens the sheet from a button, and returns what it completed with, or
  /// null while it is open.
  Future<bool? Function()> open(WidgetTester tester) async {
    bool? result;
    await tester.pumpLocalizedPage(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await PremiumSheet.show(
              context,
              feature: Feature.officialExam,
              offer: Entitlement.premium,
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
      providers: [
        RepositoryProvider<EntitlementRepository>.value(value: entitlements),
      ],
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    return () => result;
  }

  Finder buyButton() => find.byKey(PremiumSheetView.buyButtonKey);

  testWidgets('says the free ones are spent, what Premium gives, its price', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Has hecho tus 3 exámenes oficiales gratis'), findsOne);
    expect(
      find.text('Con Premium no tienes límites, hasta el día del examen.'),
      findsOne,
    );
    expect(find.text('Exámenes oficiales ilimitados'), findsOne);
    expect(find.text('Desbloquear por 9,99 €'), findsOne);
    expect(find.text('Pago único, sin suscripción.'), findsOne);
  });

  testWidgets('buying closes it, unlocked', (tester) async {
    final result = await open(tester);

    await tester.tap(buyButton());
    await tester.pumpAndSettle();

    expect(entitlements.boughtOffers, hasLength(1));
    expect(find.byType(PremiumSheetView), findsNothing);
    expect(result(), isTrue);
  });

  testWidgets('"Ahora no" closes it, still locked', (tester) async {
    final result = await open(tester);

    await tester.tap(find.byKey(PremiumSheetView.notNowButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumSheetView), findsNothing);
    expect(result(), isFalse);
    expect(entitlements.boughtOffers, isEmpty);
  });

  testWidgets('stays open, and says so, when the payment is pending', (
    tester,
  ) async {
    final result = await open(tester);
    entitlements.nextOutcome = const PendingPurchaseOutcome();

    await tester.tap(buyButton());
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Tu pago está pendiente. Premium se activará en cuanto se complete.',
      ),
      findsOne,
    );
    expect(result(), isNull);
  });

  testWidgets('cannot buy where the store does not sell it', (tester) async {
    entitlements.offers = {};
    await open(tester);

    expect(find.text('Desbloquear'), findsOne);
    expect(tester.widget<AppButton>(buyButton()).onPressed, isNull);
    expect(
      find.text('Premium no se puede comprar en esta versión de la app.'),
      findsOne,
    );
  });

  testWidgets('offers to try again when the store is unreachable', (
    tester,
  ) async {
    entitlements.storeAvailable = false;
    await open(tester);

    expect(find.text('No se ha podido conectar con la tienda.'), findsOne);

    entitlements.storeAvailable = true;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Desbloquear por 9,99 €'), findsOne);
  });
}
