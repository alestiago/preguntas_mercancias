import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/premium/widgets/premium_emblem.dart';
import 'package:quiz_app_test/fixtures.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  Future<void> pumpEmblem(WidgetTester tester) {
    return tester.pumpWidget(
      UiKitApp(
        theme: QuizAppFixtures.theme,
        home: const Center(
          child: PremiumEmblem(
            diameter: 84,
            size: Size(160, 96),
            specks: [
              PremiumSpeck(
                PremiumSpeckShape.sparkle,
                center: Offset(40, 0),
                size: 10,
              ),
            ],
            ripple: true,
          ),
        ),
      ),
    );
  }

  testWidgets('plays once, then stops', (tester) async {
    await pumpEmblem(tester);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('appears as it ends with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpEmblem(tester);

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('is hidden from screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpEmblem(tester);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    semantics.dispose();
  });
}
