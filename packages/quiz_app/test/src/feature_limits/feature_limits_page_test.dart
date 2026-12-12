import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/testing.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  Finder row(Feature feature, String text) => find.descendant(
    of: find.byKey(FeatureLimitsView.rowKey(feature)),
    matching: find.text(text),
  );

  // Through the whole app, from the developer options of the settings.
  testWidgets('a developer sees what each feature allows and used', (
    tester,
  ) async {
    final at = FakeEntitlementRepository.useTime;
    await tester.pumpApp(
      loadQuestions: (_) async => QuizAppFixtures.questions(),
      examRepository: FakeExamRepository.closedAfterTest(),
      entitlementRepository: FakeEntitlementRepository.closedAfterTest(
        policy: const FeaturePolicy(
          free: {
            Feature.officialExam: UsageLimitFeatureRule(3),
            Feature.simulacro: UsageLimitFeatureRule(
              2,
              window: Duration(days: 1),
            ),
            Feature.customPreset: TrialPeriodFeatureRule(Duration(days: 7)),
            Feature.fullSearch: PreviewFeatureRule(3),
          },
        ),
        uses: {
          Feature.officialExam: [at],
          Feature.simulacro: [at.subtract(const Duration(hours: 2))],
        },
      ),
    );
    await QuizAppRobot(tester).openSettings();
    await tester.ensureVisible(find.byKey(SettingsPage.featureLimitsTileKey));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SettingsPage.featureLimitsTileKey));
    await tester.pumpAndSettle();

    expect(find.text('Límites'), findsOneWidget);
    expect(row(Feature.officialExam, 'Exámenes oficiales'), findsOneWidget);
    expect(
      row(Feature.officialExam, 'Usados: 1 de 3 · No se renueva'),
      findsOneWidget,
    );
    expect(
      row(
        Feature.simulacro,
        'Usados: 1 de 2 · Recuperas un uso el 4 dic 2026 16:42',
      ),
      findsOneWidget,
    );
    expect(
      row(Feature.customPreset, 'Prueba de 7 días · Empieza con el primer uso'),
      findsOneWidget,
    );
    expect(
      row(Feature.fullSearch, 'Solo los 3 primeros resultados'),
      findsOneWidget,
    );
  });
}
