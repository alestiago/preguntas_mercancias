import 'package:flutter_test/flutter_test.dart';
import 'package:pm_app/src/pm_configuration.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('names its storage', () {
    // A different name loses the progress of installed apps.
    expect(pmConfiguration.storageName, 'preguntas_mercancias');
    expect(pmConfiguration.questionBank.id, 'mercancias');
  });

  group('feature policy', () {
    FeatureAccess accessOf({
      Set<Entitlement> owned = const {},
      int officialExamsUsed = 0,
    }) => FeatureAccess(
      policy: pmConfiguration.featurePolicy,
      owned: owned,
      uses: {
        Feature.officialExam: List.filled(
          officialExamsUsed,
          DateTime(2026, 12, 1),
        ),
      },
      at: DateTime(2026, 12, 12),
    );

    test('gives three official exams for free, for good', () {
      expect(
        accessOf().decide(Feature.officialExam),
        isA<AllowedFeatureDecision>()
            .having((decision) => decision.remaining, 'remaining', 3)
            .having((decision) => decision.limit, 'limit', 3),
      );
      // Years later, still used: the limit is for a lifetime.
      expect(
        accessOf(officialExamsUsed: 3).decide(Feature.officialExam),
        isA<DeniedFeatureDecision>()
            .having((decision) => decision.canUnlock, 'canUnlock', isTrue)
            .having(
              (decision) => decision.suggestedEntitlement,
              'suggestedEntitlement',
              Entitlement.premium,
            ),
      );
    });

    test('Premium makes the official exam unlimited', () {
      expect(
        accessOf(
          owned: {Entitlement.premium},
          officialExamsUsed: 10,
        ).decide(Feature.officialExam),
        const AllowedFeatureDecision(grantedBy: Entitlement.premium),
      );
    });

    test('Premium lasts a year', () {
      expect(
        pmConfiguration.featurePolicy.durations[Entitlement.premium],
        const Duration(days: 365),
      );
    });

    test('saving your own presets needs Premium', () {
      expect(
        accessOf().decide(Feature.customPreset),
        isA<DeniedFeatureDecision>()
            .having(
              (decision) => decision.reason,
              'reason',
              FeatureDenialReason.locked,
            )
            .having(
              (decision) => decision.suggestedEntitlement,
              'suggestedEntitlement',
              Entitlement.premium,
            ),
      );
      expect(
        accessOf(owned: {Entitlement.premium}).decide(Feature.customPreset),
        const AllowedFeatureDecision(grantedBy: Entitlement.premium),
      );
    });

    test('limits nothing else', () {
      final access = accessOf();

      for (final feature in Feature.values) {
        if (feature == Feature.officialExam ||
            feature == Feature.customPreset) {
          continue;
        }
        expect(
          access.decide(feature),
          const AllowedFeatureDecision(),
          reason: feature.id,
        );
      }
    });
  });

  test('its bank is bundled with the app', () async {
    final bank = bundledQuestionBank(pmConfiguration.questionBank);
    addTearDown(bank.close);
    final catalog = await bank.loadCatalog();

    expect(catalog.questions, hasLength(4475));
    // The first onboarding page states a lower bound.
    expect(catalog.questions.length, greaterThanOrEqualTo(4000));
  });

  group('onboarding', () {
    Future<OnboardingContent> readOnboarding(WidgetTester tester) =>
        tester.readLocalized(pmConfiguration, pmConfiguration.onboarding);

    testWidgets('the first page states the lower bound of the bank', (
      tester,
    ) async {
      final onboarding = await readOnboarding(tester);

      expect(onboarding.steps.first.body, contains('4000+'));
    });

    testWidgets('the first page names who publishes the questions in bold', (
      tester,
    ) async {
      final onboarding = await readOnboarding(tester);

      expect(
        onboarding.steps.first.body,
        contains('**Ministerio de Transportes**'),
      );
    });

    testWidgets('the last page states the length of the exam', (tester) async {
      final onboarding = await readOnboarding(tester);

      expect(onboarding.steps.last.body, contains('30 preguntas'));
    });
  });

  group('study tips', () {
    Future<List<StudyTip>> readStudyTips(WidgetTester tester) =>
        tester.readLocalized(pmConfiguration, pmConfiguration.studyTips);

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
