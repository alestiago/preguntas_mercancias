import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/exam_setup/widgets/exam_free_uses_line.dart';
import 'package:quiz_app/src/shared/feature_availability.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    FeatureAvailability availability, {
    String name = 'Examen oficial',
  }) {
    return tester.pumpLocalizedPage(
      Scaffold(
        body: ExamFreeUsesLine(availability: availability, name: name),
      ),
    );
  }

  Finder text(String text) => find.text(text, findRichText: true);

  testWidgets('ticks the ones done and dots the ones left', (tester) async {
    await pump(tester, const FeatureAvailable(remaining: 2, limit: 3));

    expect(
      text('Te quedan 2 de 3 simulacros gratis de Examen oficial'),
      findsOne,
    );
    expect(find.byIcon(Icons.check), findsOne);
  });

  testWidgets('shows a name as typed, even with markdown in it', (
    tester,
  ) async {
    await pump(
      tester,
      const FeatureAvailable(remaining: 1, limit: 3),
      name: '*Rápido* [v2]',
    );

    expect(
      text('Te queda 1 de 3 simulacros gratis de *Rápido* [v2]'),
      findsOne,
    );
  });

  testWidgets('says all are done once locked', (tester) async {
    await pump(
      tester,
      const FeatureLocked(
        feature: Feature.officialExam,
        entitlement: Entitlement.premium,
        spentLimit: 3,
      ),
    );

    expect(
      text('Has hecho tus 3 simulacros gratis de Examen oficial'),
      findsOne,
    );
    expect(find.byIcon(Icons.check), findsNWidgets(3));
  });

  testWidgets('leaves the marks out when there are too many', (tester) async {
    await pump(tester, const FeatureAvailable(remaining: 5, limit: 20));

    expect(
      text('Te quedan 5 de 20 simulacros gratis de Examen oficial'),
      findsOne,
    );
    expect(find.byIcon(Icons.check), findsNothing);
  });

  test('counts only what has a limit', () {
    expect(ExamFreeUsesLine.counts(const FeatureAvailable()), isFalse);
    expect(
      ExamFreeUsesLine.counts(const FeatureAvailable(remaining: 1, limit: 3)),
      isTrue,
    );
    expect(
      ExamFreeUsesLine.counts(
        const FeatureLocked(
          feature: Feature.officialExam,
          entitlement: Entitlement.premium,
        ),
      ),
      isFalse,
    );
  });
}
