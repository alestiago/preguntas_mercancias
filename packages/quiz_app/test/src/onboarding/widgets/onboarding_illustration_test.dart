import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/onboarding/widgets/onboarding_illustration.dart';

void main() {
  group('OnboardingIllustration', () {
    Future<List<double>> opacitiesAt(
      WidgetTester tester,
      double page, {
      List<Widget?> illustrations = const [SizedBox(), SizedBox(), SizedBox()],
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: OnboardingIllustration(
            illustrations: illustrations,
            page: page,
          ),
        ),
      );
      return tester
          .widgetList<Opacity>(find.byType(Opacity))
          .map((widget) => widget.opacity)
          .toList();
    }

    testWidgets('shows the current page only', (tester) async {
      expect(await opacitiesAt(tester, 1), [0, 1, 0]);
    });

    testWidgets('cross-fades between pages', (tester) async {
      expect(await opacitiesAt(tester, 0.5), [0.5, 0.5, 0]);
    });

    testWidgets('a page without an illustration shows nothing', (tester) async {
      final opacities = await opacitiesAt(
        tester,
        1,
        illustrations: const [SizedBox(), null, SizedBox()],
      );

      expect(opacities, [0, 0]);
    });
  });
}
