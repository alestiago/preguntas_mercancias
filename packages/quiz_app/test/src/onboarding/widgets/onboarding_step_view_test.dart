import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/onboarding/onboarding_content.dart';
import 'package:quiz_app/src/onboarding/widgets/onboarding_step_view.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_app/testing.dart';

void main() {
  group('OnboardingStepView', () {
    /// The text of each span in the body, with whether it's bold.
    List<(String, bool)> bodySpans(WidgetTester tester) {
      final texts = tester.widgetList<Text>(
        find.descendant(
          of: find.byKey(OnboardingStepView.bodyKey),
          matching: find.byType(Text),
        ),
      );
      final spans = <(String, bool)>[];
      for (final text in texts) {
        text.textSpan!.visitChildren((span) {
          if (span is TextSpan && span.text != null) {
            spans.add((span.text!, span.style?.fontWeight == FontWeight.w600));
          }
          return true;
        });
      }
      return spans;
    }

    testWidgets('shows a plain body without bold', (tester) async {
      await tester.pumpLocalizedPage(
        const OnboardingStepView(
          step: OnboardingStep(title: 'Título', body: 'Sin anuncios.'),
          illustrationSpace: 0,
        ),
      );

      expect(find.text('Sin anuncios.'), findsOneWidget);
      expect(bodySpans(tester), [('Sin anuncios.', false)]);
    });

    testWidgets('shows the markdown bold parts of the body in bold', (
      tester,
    ) async {
      await tester.pumpLocalizedPage(
        const OnboardingStepView(
          step: OnboardingStep(
            title: 'Título',
            body: '**Uno**, dos y **tres**.',
          ),
          illustrationSpace: 0,
        ),
      );

      expect(find.text('Uno, dos y tres.'), findsOneWidget);
      expect(bodySpans(tester), [
        ('Uno', true),
        (', dos y ', false),
        ('tres', true),
        ('.', false),
      ]);
    });
  });
}
