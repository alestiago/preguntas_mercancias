import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:scs_preguntas/src/scs_configuration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('names its storage', () {
    // A different name loses the progress of installed apps.
    expect(scsConfiguration.storageName, 'scs_preguntas');
    expect(scsConfiguration.questionBank.id, 'scs_enfermero');
  });

  test('sells nothing: every feature is free', () {
    expect(scsConfiguration.featurePolicy, FeaturePolicy.unrestricted);
  });

  test('its bank is bundled with the app', () async {
    final bank = bundledQuestionBank(scsConfiguration.questionBank);
    addTearDown(bank.close);
    final catalog = await bank.loadCatalog();

    expect(catalog.questions, hasLength(540));
    // The first onboarding page states a lower bound.
    expect(catalog.questions.length, greaterThanOrEqualTo(500));
  });

  group('onboarding', () {
    Future<OnboardingContent> readOnboarding(WidgetTester tester) =>
        tester.readLocalized(scsConfiguration, scsConfiguration.onboarding);

    testWidgets('the first page states the lower bound of the bank', (
      tester,
    ) async {
      final onboarding = await readOnboarding(tester);

      expect(onboarding.steps.first.body, contains('500+'));
    });

    testWidgets('the first page names who publishes the questions in bold', (
      tester,
    ) async {
      final onboarding = await readOnboarding(tester);

      expect(
        onboarding.steps.first.body,
        contains('**Servicio Canario de la Salud**'),
      );
    });

    testWidgets('the last page states the length of the exam', (tester) async {
      final onboarding = await readOnboarding(tester);

      expect(onboarding.steps.last.body, contains('30 preguntas'));
    });
  });

  testWidgets('cites the source of the questions', (tester) async {
    final credits = await tester.readLocalized(
      scsConfiguration,
      scsConfiguration.questionCredits!,
    );

    // The SCS allows reuse only if the source is cited.
    expect(credits, contains('Servicio Canario'));
    expect(credits, contains('no es oficial'));
  });

  group('study tips', () {
    Future<List<StudyTip>> readStudyTips(WidgetTester tester) =>
        tester.readLocalized(scsConfiguration, scsConfiguration.studyTips);

    testWidgets('every tip has a title, a body and its evidence', (
      tester,
    ) async {
      final tips = await readStudyTips(tester);

      expect(tips, isNotEmpty);
      for (final tip in tips) {
        expect(tip.title, isNotEmpty, reason: tip.id);
        expect(tip.body, isNotEmpty, reason: tip.id);
        // Evidence quotes the figures of the bank's analysis report.
        expect(tip.evidence, contains(RegExp(r'\d')), reason: tip.id);
      }
    });

    testWidgets('ids differ: they will be stored once tips are remembered', (
      tester,
    ) async {
      final ids = [for (final tip in await readStudyTips(tester)) tip.id];

      expect(ids.toSet(), hasLength(ids.length));
    });

    testWidgets('include myths: what does not work is a tip too', (
      tester,
    ) async {
      final tips = await readStudyTips(tester);

      expect(tips.map((tip) => tip.kind), containsAll(StudyTipKind.values));
    });
  });
}
